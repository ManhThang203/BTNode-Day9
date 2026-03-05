-- ========== Bài Tập 1 ==========

-- Bước 1: Thêm cột price_at_purchase
-- Sửa cấu trúc bảng order_items

ALTER TABLE order_items 
ADD COLUMN price_at_purchase DECIMAL(10, 2) NOT NULL DEFAULT 0;

-- Bước 2: Điền dữ liệu từ current_price của products
UPDATE order_items oi
JOIN products p ON oi.product_id = p.id
SET oi.price_at_purchase = p.current_price;

-- Bước 3: Tính tổng doanh thu
SELECT SUM(quantity * price_at_purchase)  tong_doanh_thu
FROM order_items;

-- ========== Bài Tập 2 ==========
-- Top 5 khách hàng chi tiêu nhiều nhất tháng 1/2026

SELECT u.id, u.full_name, SUM(oi.quantity * oi.price_at_purchase) tong_thanh_tien
FROM users u
JOIN orders o ON o.user_id = u.id  
JOIN order_items oi ON  oi.order_id = o.id
WHERE o.status = "completed"
   AND YEAR(o.order_date) = 2026
   AND MONTH(o.order_date) = 1 
GROUP BY u.id, u.full_name
ORDER BY tong_thanh_tien DESC
LIMIT 5

-- ========== Bài Tập 3 ==========
-- Top 5 user bình luận nhiều nhất tháng 1/2026

SELECT u.id, u.full_name, count(c.id) so_luong_binh_luan
FROM users u
JOIN comments c ON c.user_id = u.id
WHERE YEAR(c.created_at) = 2026
  AND MONTH(c.created_at) = 1
GROUP BY u.id, u.full_name
ORDER BY so_luong_binh_luan DESC
LIMIT 5;

-- ========== Bài Tập 4 ==========
-- Tất cả sản phẩm kèm số lượng bình luận

SELECT p.id, p.name, p.current_price, COUNT(c.id) so_luong_binh_luan
FROM products p
LEFT JOIN comments c ON c.product_id = p.id
GROUP BY p.id, p.name, p.current_price
ORDER BY so_luong_binh_luan DESC;

-- ========== Bài Tập 5 ==========
-- Khách hàng chi tiêu hơn mức trung bình

-- Tính chi tiêu từng người
-- Dùng With để đặt tên cho bảng tạm thời
WITH chi_tieu_tung_nguoi AS (
    SELECT 
        u.id,
        u.full_name,
        SUM(oi.quantity * oi.price_at_purchase) AS tong_chi_tieu
    FROM users u
    JOIN orders o ON o.user_id = u.id
    JOIN order_items oi ON oi.order_id = o.id
    WHERE o.status = 'completed'
      AND YEAR(o.order_date) = 2026
      AND MONTH(o.order_date) = 1
    GROUP BY u.id, u.full_name
)
-- Tính Trung bình rồi so sánh

SELECT id, full_name, tong_chi_tieu,
-- sư dụng subquery
-- AVG là hàm tính trung bình
(SELECT AVG(tong_chi_tieu) FROM chi_tieu_tung_nguoi)  muc_trung_binh
FROM chi_tieu_tung_nguoi
WHERE tong_chi_tieu > (SELECT AVG(tong_chi_tieu) FROM chi_tieu_tung_nguoi)
ORDER BY tong_chi_tieu DESC;

-- ========== Bài Tập 6 ==========
-- Sản phẩm bán nhiều nhất theo từng danh mục

-- Bước 1: Tính tổng số lượng bán của từng sản phẩm
-- đặt tên bằng này tạm thời là tong_ban
WITH tong_ban AS (
    SELECT 
        p.category,
        p.name,
        SUM(oi.quantity) AS tong_so_luong
    FROM products p
    JOIN order_items oi ON oi.product_id = p.id
    GROUP BY p.id, p.category, p.name
),
-- Bước 2: Lấy max theo từng danh mục
-- đặt tên bảng này là max_theo_danh_muc
max_theo_danh_muc AS (
    SELECT category, MAX(tong_so_luong) AS max_so_luong
    FROM tong_ban
    GROUP BY category 
)

-- SELECT * FROM max_theo_danh_muc;
-- Bước 3: từ bảng tổng lấy ra cột, nối với bảng max_theo_danh_muc 
SELECT 
    tb.category,
    tb.name,
    tb.tong_so_luong
FROM tong_ban tb
JOIN max_theo_danh_muc m 
    ON tb.category = m.category 
    AND tb.tong_so_luong = m.max_so_luong
ORDER BY tb.category;


-- ========== Bài Tập 7 ==========
-- Báo cáo tổng hợp từng khách hàng tháng 1/2026

SELECT 
    u.full_name,
		-- DISTINCT hàm lại trùng giá trị
    COUNT(DISTINCT o.id) AS tong_don_hang,
    SUM(oi.quantity * oi.price_at_purchase) AS tong_chi_tieu,
    COUNT(DISTINCT c.id) AS so_binh_luan,
    SUM(oi.quantity * oi.price_at_purchase) 
        / COUNT(DISTINCT o.id) AS don_hang_trung_binh
FROM users u
JOIN orders o ON o.user_id = u.id
JOIN order_items oi ON oi.order_id = o.id
LEFT JOIN comments c 
    ON c.user_id = u.id
    AND YEAR(c.created_at) = 2026
    AND MONTH(c.created_at) = 1
WHERE YEAR(o.order_date) = 2026
  AND MONTH(o.order_date) = 1
GROUP BY u.id, u.full_name
ORDER BY tong_chi_tieu DESC;

-- ========== Bài Tập 8 ==========
-- Sản phẩm chưa từng được bán

SELECT 
    p.id,
    p.name,
    p.current_price,
    p.category
FROM products p
-- Không có sản phầm nào được bán
WHERE p.id NOT IN (
    SELECT DISTINCT product_id FROM order_items
);

-- ========== Bài Tập 9 ==========
-- Doanh thu theo từng tháng

SELECT 
    DATE_FORMAT(o.order_date, '%m/%Y') AS thang_nam,
    SUM(oi.quantity * oi.price_at_purchase) AS tong_doanh_thu,
    COUNT(DISTINCT  oi.order_id) AS so_don_hang,
    SUM(oi.quantity * oi.price_at_purchase) 
        / COUNT(DISTINCT o.id) AS gia_tri_don_trung_binh
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
GROUP BY DATE_FORMAT(o.order_date, '%m/%Y')
ORDER BY MIN(o.order_date);


-- ========== Bài Tập 10 ==========
-- Khách hàng trung thành

SELECT 
    u.full_name,
    COUNT(DISTINCT o.id) AS so_don_hang,
    SUM(oi.quantity * oi.price_at_purchase) AS tong_chi_tieu
FROM users u
JOIN orders o ON o.user_id = u.id
JOIN order_items oi ON oi.order_id = o.id
WHERE o.status = 'completed'
  AND YEAR(o.order_date) = 2026
  AND MONTH(o.order_date) = 1
GROUP BY u.id, u.full_name
HAVING COUNT(DISTINCT o.id) >= 2
   AND SUM(oi.quantity * oi.price_at_purchase) >= 30000000
ORDER BY tong_chi_tieu DESC;






