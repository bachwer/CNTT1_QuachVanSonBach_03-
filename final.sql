CREATE DATABASE Exam ;
USE Exam;


CREATE TABLE Readers (
    reader_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone_number VARCHAR(15),
    created_at DATE DEFAULT (CURRENT_DATE)
);


CREATE TABLE Membership_Details (
    card_number VARCHAR(20) PRIMARY KEY,
    reader_id INT UNIQUE,
    ranks ENUM('Standard','VIP') NOT NULL,
    expiry_date DATE NOT NULL,
    citizen_id VARCHAR(20) UNIQUE NOT NULL,
    CONSTRAINT fk_member_reader
        FOREIGN KEY (reader_id) REFERENCES Readers(reader_id)
);


CREATE TABLE Categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL,
    description TEXT
);


CREATE TABLE Books (
    book_id INT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    author VARCHAR(100),
    category_id INT,
    price DECIMAL(10,0) CHECK (price > 0),
    stock_quantity INT CHECK (stock_quantity >= 0),
    CONSTRAINT fk_book_category
        FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);


CREATE TABLE Loan_Records (
    loan_id INT PRIMARY KEY,
    reader_id INT,
    book_id INT,
    borrow_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    CONSTRAINT fk_loan_reader FOREIGN KEY (reader_id) REFERENCES Readers(reader_id),
    CONSTRAINT fk_loan_book FOREIGN KEY (book_id) REFERENCES Books(book_id),
    CONSTRAINT chk_due_date CHECK (due_date > borrow_date)
);


INSERT INTO Readers VALUES
(1,'Nguyen Van A','anv@gmail.com','901234567','2022-01-15'),
(2,'Tran Thi B','btt@gmail.com','912345678','2022-05-20'),
(3,'Le Van C','cle@yahoo.com','922334455','2023-02-10'),
(4,'Pham Minh D','dpham@hotmail.com','933445566','2023-11-05'),
(5,'Hoang Anh E','ehoang@gmail.com','944556677','2024-01-12');


INSERT INTO Membership_Details VALUES
('CARD-001',1,'Standard','2025-01-15','123456789'),
('CARD-002',2,'VIP','2025-05-20','234567890'),
('CARD-003',3,'Standard','2024-02-10','345678901'),
('CARD-004',4,'VIP','2025-11-05','456789012'),
('CARD-005',5,'Standard','2026-01-12','567890123');


INSERT INTO Categories VALUES
(1,'IT','Sách về công nghệ thông tin và lập trình'),
(2,'Kinh Te','Sách kinh doanh, tài chính, khởi nghiệp'),
(3,'Van Hoc','Tiểu thuyết, truyện ngắn, thơ'),
(4,'Ngoai Ngu','Sách học tiếng Anh, Nhật, Hàn'),
(5,'Lich Su','Sách nghiên cứu lịch sử, văn hóa');


INSERT INTO Books VALUES
(1,'Clean Code','Robert C. Martin',1,450000,10),
(2,'Dac Nhan Tam','Dale Carnegie',2,150000,50),
(3,'Harry Potter 1','J.K. Rowling',3,250000,5),
(4,'IELTS Reading','Cambridge',4,180000,0),
(5,'Dai Viet Su Ky','Le Van Huu',5,300000,20);


INSERT INTO Loan_Records VALUES
(1,1,3,'2023-09-01','2023-09-10',NULL),
(2,2,1,'2023-08-01','2023-08-15','2023-08-14'),
(3,3,3,'2023-11-01','2023-11-10',NULL),
(4,4,5,'2023-07-01','2023-07-10','2023-07-08'),
(5,5,2,'2024-01-05','2024-01-15',NULL);



UPDATE Loan_Records lr
JOIN Books b ON lr.book_id = b.book_id
JOIN Categories c ON b.category_id = c.category_id
SET lr.due_date = lr.due_date + INTERVAL 7 DAY
WHERE c.category_name = 'Van Hoc'
  AND lr.return_date IS NULL;
  

DELETE FROM Loan_Records
WHERE return_date IS NOT NULL
  AND borrow_date < '2023-10-01';
    
  
  
  
  
-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN (15 ĐIỂM)
  
-- Câu 1 (5đ): Viết câu lệnh lấy ra danh sách các cuốn sách (book_id, title, price) thuộc danh mục 'IT' và có giá bán lớn hơn 200.000 VNĐ.
SELECT b.book_id, b.title, b.price
FROM Books b
JOIN Categories c ON b.category_id = c.category_id
WHERE c.category_name = 'IT'
  AND b.price > 200000;
  
  
-- Câu 2 (5đ): Lấy ra thông tin độc giả (reader_id, full_name, email) đã đăng ký tài khoản trong năm 2022 và có địa chỉ Email thuộc tên miền '@gmail.com'.
SELECT reader_id, full_name, email
FROM Readers
WHERE YEAR(created_at) = 2022
  AND email LIKE '%@gmail.com';

  
  
-- Câu 3 (5đ): Hiển thị danh sách 5 cuốn sách có giá trị cao nhất, sắp xếp theo thứ tự giảm dần. Yêu cầu sử dụng LIMIT và OFFSET để bỏ qua 2 cuốn sách đắt nhất đầu tiên (lấy từ cuốn thứ 3 đến thứ 7).

SELECT book_id, title, price
FROM Books
ORDER BY price DESC
LIMIT 5 OFFSET 2;




-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO (20 ĐIỂM)

-- Câu 1 (6đ): Viết truy vấn để hiển thị các thông tin gômg: Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày trả. Chỉ hiển thị các đơn mượn chưa trả sách.

SELECT lr.loan_id, r.full_name, b.title,
       lr.borrow_date, lr.return_date
FROM Loan_Records lr
JOIN Readers r ON lr.reader_id = r.reader_id
JOIN Books b ON lr.book_id = b.book_id
WHERE lr.return_date IS NULL;



-- Câu 2 (7đ): Tính tổng số lượng sách đang tồn kho (stock_quantity) của từng danh mục (category_name). Chỉ hiển thị những danh mục có tổng tồn kho lớn hơn 10.
SELECT c.category_name,
       SUM(b.stock_quantity) AS total_stock
FROM Categories c
JOIN Books b ON c.category_id = b.category_id
GROUP BY c.category_name
HAVING total_stock > 10;

-- - Câu 3 (7đ): Tìm ra thông tin độc giả (full_name) có hạng thẻ là 'VIP' nhưng chưa từng mượn cuốn sách nào có giá trị lớn hơn 300.000 VNĐ.
SELECT r.full_name
FROM Readers r
JOIN Membership_Details m ON r.reader_id = m.reader_id
WHERE m.ranks = 'VIP'
AND r.reader_id NOT IN (
    SELECT lr.reader_id
    FROM Loan_Records lr
    JOIN Books b ON lr.book_id = b.book_id
    WHERE b.price > 300000
);


-- PHẦN 4: INDEX VÀ VIEW (10 ĐIỂM)

-- - Câu 1 (5đ): Tạo một Composite Index đặt tên là idx_loan_dates trên bảng Loan_Records bao gồm hai cột: borrow_date và return_date để tăng tốc độ truy vấn lịch sử mượn.
CREATE INDEX idx_loan_dates
ON Loan_Records (borrow_date, return_date);

CREATE VIEW vw_overdue_loans AS
SELECT lr.loan_id, r.full_name, b.title,
       lr.borrow_date, lr.due_date
FROM Loan_Records lr
JOIN Readers r ON lr.reader_id = r.reader_id
JOIN Books b ON lr.book_id = b.book_id
WHERE lr.return_date IS NULL
  AND CURDATE() > lr.due_date;
  

select * from vw_overdue_loans;



-- PHẦN 5: TRIGGER (10 ĐIỂM)

-- - Câu 1 (5đ): Viết Trigger trg_after_loan_insert. Khi một phiếu mượn mới được thêm vào bảng Loan_Records, hãy tự động trừ số lượng tồn kho (stock_quantity) của cuốn sách tương ứng trong bảng Books đi 1 đơn vị.

DELIMITER $$

create trigger trg_after_loan_insert
AFTER INSERT ON Loan_Records
FOR EACH ROW
BEGIN
    UPDATE Books
    SET stock_quantity = stock_quantity - 1
    WHERE book_id = NEW.book_id;
END$$



-- - Câu 2 (5đ): Viết Trigger trg_prevent_delete_active_reader. Ngăn chặn việc xóa thông tin độc giả trong bảng Readers nếu độc giả đó vẫn còn sách đang mượn (tức là tồn tại bản ghi trong Loan_Records mà return_date là NULL). Gợi ý: Sử dụng SIGNAL SQLSTATE.

create trigger trg_prevent_delete_active_reader
BEFORE DELETE ON Readers
for each row
BEGIN
    IF EXISTS (
        SELECT 1 FROM Loan_Records
        WHERE reader_id = OLD.reader_id
          AND return_date IS NULL
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Khong the xoa doc gia dang muon sach';
    END IF;
END$$
DELIMITER ;




-- PHẦN 6: STORED PROCEDURE (20 ĐIỂM)

DELIMITER $$

create procedure sp_check_availability (
    IN p_book_id INT,
    OUT p_message VARCHAR(50)
)
BEGIN
    DECLARE v_stock INT;

    SELECT stock_quantity INTO v_stock
    FROM Books
    WHERE book_id = p_book_id;

    IF v_stock = 0 THEN
        SET p_message = 'Het hang';
    ELSEIF v_stock <= 5 THEN
        SET p_message = 'Sap het';
    ELSE
        SET p_message = 'Con hang';
    END IF;
END$$

select * from Books;







-- - Câu 2 (10đ): Viết Procedure sp_return_book_transaction để xử lý trả sách an toàn với Transaction:
create procedure sp_return_book_transaction (
    IN p_loan_id INT
)
BEGIN
    DECLARE v_book_id INT;
    DECLARE v_return_date DATE;

    START TRANSACTION;

    SELECT book_id, return_date
    INTO v_book_id, v_return_date
    FROM Loan_Records
    WHERE loan_id = p_loan_id
    FOR UPDATE;

    IF v_return_date IS NOT NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Sach da tra roi';
    END IF;

    UPDATE Loan_Records
    SET return_date = CURDATE()
    WHERE loan_id = p_loan_id;

    UPDATE Books
    SET stock_quantity = stock_quantity + 1
    WHERE book_id = v_book_id;

    COMMIT;
END$$

DELIMITER ;

select * from Loan_Records;

call sp_return_book_transaction(5);





