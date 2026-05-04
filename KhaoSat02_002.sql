-- Tao database
CREATE DATABASE khaosat02;
USE khaosat02;

-- tao bang Movies 
CREATE TABLE Movies(
	movie_id VARCHAR(5) PRIMARY KEY NOT NULL,
    title VARCHAR(150) NOT NULL UNIQUE,
    genre VARCHAR(50) NOT NULL,
    duration INT NOT NULL,
    ticket_price DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL
);
-- tao bang Customers 
CREATE TABLE Customers(
	customer_id VARCHAR(5) PRIMARY KEY NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL,
    customer_type VARCHAR(50) NOT NULL
);

-- TAO BANG Bookings 
CREATE TABLE Bookings(
	booking_id INT PRIMARY KEY AUTO_INCREMENT,
    movie_id VARCHAR(5) NOT NULL, 
    customer_id VARCHAR(5) NOT NULL,
    booking_date DATE,
    seat_number VARCHAR(10),
	FOREIGN KEY (movie_id) REFERENCES Movies(movie_id),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- TAO BANG Payments 
CREATE TABLE Payments(
	payment_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT NOT NULL, 
    amount DECIMAL(10,2),
    payment_method VARCHAR(50) NOT NULL,
    FOREIGN KEY (booking_id) REFERENCES Bookings(booking_id)
);

-- Thêm ràng buộc cho cột duration: thời lượng phải lớn hơn 0.
ALTER TABLE Movies
ADD CONSTRAINT chk_duration CHECK(duration > 0);

-- Thiết lập giá trị mặc định cho cột status là 'Coming Soon'.
ALTER TABLE Movies
ALTER status SET DEFAULT 'Coming Soon';

-- Thêm cột release_year (INT) vào bảng Movies.
ALTER TABLE Movies
ADD release_year INT;

-- PHẦN 2: Chèn dữ liệu và Thao tác
-- chen bang movies
INSERT INTO Movies
VALUES 
	('V01', 'Lật Mặt 7', 'Gia đình', 138, 100000.00, 'Showing', 2024),
	('V02', 'Dune 2', 'Hành động', 166, 120000.00, 'Ended', 2024),
	('V03', 'Conan 27', 'Hoạt hình', 110, 90000.00, 'Showing', 2024),
	('V04', 'Mai', 'Tâm lý', 131, 100000.00, 'Ended', 2024),
	('V05', 'Joker 2', 'Tâm lý', 138, 150000.00, 'Showing', 2024) ;
    
-- chen bang Customers
INSERT INTO Customers
VALUES 
	('C01', 'Phạm Minh Tuấn', 'tuan.pm@gmail.com', '0912223344', 'VIP'),
	('C02', 'Nguyễn Thu Thủy', 'thuy.nt@gmail.com', '0987778899', 'Standard'),
	('C03', 'Trần Trung Kiên', 'kien.tt@gmail.com', '0944556677', 'Student'),
	('C04', 'Hoàng Bảo Yến', 'yen.hb@gmail.com', '0966112233', 'Standard'),
	('C05', 'Ngô Quang Huy', 'huy.nq@gmail.com', '0977889900', 'VIP') ;

-- chen bang bookings
INSERT INTO Bookings
VALUES
	(1, 'V01', 'C01', '2025-11-10', 'A12'),
	(2, 'V03', 'C03', '2025-11-12', 'B05'),
	(3, 'V05', 'C05', '2025-11-15', 'F01'),
	(4, 'V01', 'C02', '2025-12-01', 'A13'),
	(5, 'V03', 'C01', '2025-12-05', 'C10'),
	(6, 'V05', 'C04', '2025-12-10', 'G08') ;
    
-- chen bang Payments 
INSERT INTO Payments 
VALUES 
	(1, 1, 100000.00, 'Ví điện tử'),
	(2, 2, 90000.00, 'Tiền mặt'),
	(3, 3, 150000.00, 'Thẻ'); 

-- Cập nhật customer_type của khách hàng 'C02' thành 'VIP'.
UPDATE Customers
SET customer_type = 'VIP'
WHERE customer_id = 'C02';

-- Giảm giá vé (ticket_price) đi 5% cho các phim thuộc thể loại 'Tâm lý'.
UPDATE Movies
SET ticket_price = ticket_price * 0.95
WHERE genre = 'Tâm lý';

-- Xóa các thanh toán (Payments) có số tiền nhỏ hơn 100,000.
DELETE FROM Payments
WHERE amount < 100000;

-- Cập nhật status của các phim sản xuất trước năm 2024 thành 'Ended'.
UPDATE Movies 
SET status = 'Ended'
WHERE YEAR(release_year) = 2024;

-- Cập nhật seat_number thành 'S00' cho khách 'C01' mượn trong tháng 11/2025 mà chưa có số ghế. 
UPDATE Bookings
SET seat_number = 'S00' 
WHERE customer_id = 'C01' AND MONTH(booking_date)= 11 AND YEAR(booking_date)= 2025;

-- PHẦN 3: Truy vấn dữ liệu
-- Liệt kê phim có giá vé từ 80,000 đến 120,000.
SELECT *
FROM  Movies
WHERE ticket_price BETWEEN 80000 AND 120000;

-- Lấy full_name, email của khách hàng họ 'Nguyễn'.
SELECT full_name, email
FROM Customers
WHERE full_name LIKE '%Nguyễn%';

-- Hiển thị title, genre, sắp xếp theo duration giảm dần.
SELECT title, genre,duration 
FROM Movies
ORDER BY duration DESC;

-- Lấy ra 3 bộ phim mới nhất (theo release_year).
SELECT *
FROM Movies
ORDER BY release_year ASC
LIMIT 3 ;

-- Hiển thị đơn đặt vé diễn ra trong tháng 11/2025.
SELECT *
FROM Bookings 
WHERE MONTH(booking_date) = 11 AND YEAR(booking_date) = 2025;

-- Tìm phim có tên bắt đầu bằng 'L' hoặc kết thúc bằng 'i'.
SELECT title
FROM Movies 
WHERE title LIKE 'L%' OR title LIKE '%i';

-- Lấy đơn đặt vé từ ngày '2025-11-01' đến '2025-12-15'.
SELECT *
FROM Bookings 
WHERE booking_date BETWEEN '2025-11-01' AND '2025-12-15';

-- Sắp xếp danh sách khách hàng theo tên (A-Z).
SELECT full_name
FROM Customers 
ORDER BY full_name ASC;

-- Nâng cao
-- Hiển thị thông tin đặt vé của khách hàng loại 'VIP'
SELECT 	c.full_name , c.email, c.phone, c.customer_type
FROM Customers c 
JOIN Bookings b
ON c.customer_id = b.customer_id
WHERE c.customer_type = 'VIP';

-- Thống kê mỗi thể loại có bao nhiêu bộ phim.
SELECT genre, COUNT(title) AS 'So luong phim' 
FROM Movies
GROUP BY genre;

-- Tính tổng số tiền mỗi khách đã thanh toán.