CREATE DATABASE LibraryDB;
USE LibraryDB;
CREATE TABLE Books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    author  VARCHAR(150) NOT NULL,
    category VARCHAR(100) NULL,
    isbn  VARCHAR(20)  NOT NULL,
    publish_year YEAR  NULL,
    quantity INT   NOT NULL DEFAULT 0,
    CONSTRAINT uq_books_isbn  UNIQUE (isbn),          
    CONSTRAINT chk_books_qty CHECK (quantity >= 0)   
);


CREATE TABLE Members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL,
    phone VARCHAR(20)  NULL,
    membership_date  DATE NOT NULL DEFAULT (CURRENT_DATE), 
    CONSTRAINT uq_members_email UNIQUE (email)
);

CREATE TABLE Borrowing (
    borrowing_id  INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT  NOT NULL,
    book_id INT  NOT NULL,
    borrow_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    due_date DATE NULL,                               /*law null yb2a lsa borrowed*/
    return_date DATE NULL,  
    status  ENUM('Borrowed','Returned','Late Return') NOT NULL DEFAULT 'Borrowed',
    CONSTRAINT fk_borrowing_member FOREIGN KEY (member_id) REFERENCES Members(member_id),
    CONSTRAINT fk_borrowing_book   FOREIGN KEY (book_id)   REFERENCES Books(book_id),
    CONSTRAINT chk_return_after_borrow CHECK (return_date IS NULL OR return_date >= borrow_date)
);


CREATE INDEX idx_borrowing_member ON Borrowing(member_id);                  /*    <== 3amlt index 3shan l search   */

CREATE INDEX idx_borrowing_book ON Borrowing(book_id);
CREATE INDEX idx_borrowing_due ON Borrowing(due_date, return_date); 

/*   3mlna trigger byrun 2bl kol 3mlit borrow byt2kd mn shorout l borrow 2bl ma ydefh fl table  */

DELIMITER $$

CREATE TRIGGER trg_borrowing_before_insert
BEFORE INSERT ON Borrowing
FOR EACH ROW
BEGIN
    DECLARE v_qty INT DEFAULT 0;
    DECLARE v_active INT DEFAULT 0;

    SELECT quantity INTO v_qty
    FROM Books                                                                   /* b ncheck l quantity bta3t l book 2bl mn3ml ay 7aga fl table*/
 
    WHERE book_id = NEW.book_id;

    IF v_qty IS NULL OR v_qty <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book is not available';
    END IF;

    SELECT COUNT(*) INTO v_active
    FROM Borrowing
    WHERE member_id = NEW.member_id
    AND return_date IS NULL;

    IF v_active >= 5 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Member cannot borrow more than 5 active books';
    END IF;

    SET NEW.due_date = DATE_ADD(NEW.borrow_date, INTERVAL 14 DAY);
    SET NEW.return_date = NULL;
    SET NEW.status = 'Borrowed';

END$$

DELIMITER ;
                              
 
 
 
 
 
 DELIMITER $$

CREATE TRIGGER trg_borrowing_after_insert
AFTER INSERT ON Borrowing
FOR EACH ROW                                          /*    l trigger da byshta8al ba3d l borrowing by2ll l books -1   */
BEGIN

    UPDATE Books
    SET quantity = quantity - 1
    WHERE book_id = NEW.book_id;

END$$

DELIMITER ;



DELIMITER $$                               /* trigger ms2ol 3an ta7des status bta3t l book lma l member yrga3oh & W bymna3 tasgel  erga3oh marteen*/

CREATE TRIGGER trg_borrowing_before_update
BEFORE UPDATE ON Borrowing
FOR EACH ROW
BEGIN

    IF OLD.return_date IS NOT NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'This book was already returned';
    END IF;

    IF NEW.return_date IS NOT NULL THEN

        IF NEW.return_date > OLD.due_date THEN
            SET NEW.status = 'Late Return';
        ELSE
            SET NEW.status = 'Returned';
        END IF;

    END IF;

END$$

DELIMITER ;




DELIMITER $$      /*trigger  lma l member yrga3 l book bnzawd l book quantity +1*/

CREATE TRIGGER trg_borrowing_after_update
AFTER UPDATE ON Borrowing
FOR EACH ROW
BEGIN

    IF OLD.return_date IS NULL AND NEW.return_date IS NOT NULL THEN

        UPDATE Books
        SET quantity = quantity + 1
        WHERE book_id = NEW.book_id;

    END IF;

END$$

DELIMITER ;

/* 3mlna 2 view(virtual table : 1.by3rd l borrowed books l m3 l memmbers
2.by3rd l late borrowed books  )*/
CREATE VIEW vw_currently_borrowed AS
SELECT b.borrowing_id, m.member_id, m.full_name, bk.book_id, bk.title,
       b.borrow_date, b.due_date
FROM Borrowing b
JOIN Members m  ON m.member_id = b.member_id
JOIN Books   bk ON bk.book_id  = b.book_id
WHERE b.return_date IS NULL;

CREATE VIEW vw_overdue_books AS
SELECT b.borrowing_id, m.member_id, m.full_name, m.email, m.phone,
       bk.book_id, bk.title, b.due_date,
       DATEDIFF(CURRENT_DATE, b.due_date) AS days_overdue
FROM Borrowing b
JOIN Members m  ON m.member_id = b.member_id
JOIN Books   bk ON bk.book_id  = b.book_id
WHERE b.return_date IS NULL AND b.due_date < CURRENT_DATE;

select * from vw_borrow_history;

CREATE VIEW vw_borrow_history AS
SELECT b.borrowing_id, m.member_id, m.full_name, bk.book_id, bk.title,
       b.borrow_date, b.due_date, b.return_date, b.status
FROM Borrowing b
JOIN Members m  ON m.member_id = b.member_id
JOIN Books   bk ON bk.book_id  = b.book_id;

select * from vw_borrow_history;
 SELECT DATABASE();
SHOW TRIGGERS;


INSERT INTO Books (title, author, category, isbn, publish_year, quantity) VALUES
('Clean Code','Robert C. Martin', 'Programming', '9780132350884', 2008, 3),
('The Pragmatic Programmer','Andrew Hunt','Programming', '9780201616224', 1999, 2),
('Software Testing Fundamentals','Marnie Hutcheson', 'Testing','9780471201700', 2003, 1),
('Database System Concepts',     'Abraham Silberschatz','Databases','9780078022159', 2019, 4),
('Out of Stock Book','Test Author','General','9780000000001', 2020, 0);



INSERT INTO Members (full_name, email, phone) VALUES
('Ahmed Ali','ahmed.ali@example.com','01001234567'),
('Sara Hassan','sara.hassan@example.com','01112345678'),
('Omar Khaled','omar.khaled@example.com', NULL);


-- Borrow some books (triggers set due_date and decrease quantity)
INSERT INTO Borrowing (member_id, book_id) VALUES (1, 1), (1, 2), (2, 3);

-- Old borrow to demonstrate an overdue book
INSERT INTO Borrowing (member_id, book_id, borrow_date) VALUES (3, 4, DATE_SUB(CURRENT_DATE, INTERVAL 30 DAY));


 -- Return  one book (sets status + increases quantity)
UPDATE Borrowing SET return_date = CURRENT_DATE WHERE borrowing_id = 1;

-- testing :

SELECT book_id, title, quantity FROM Books;
SELECT book_id, title, quantity FROM Books WHERE book_id = 1;
 
 SELECT book_id, title, quantity FROM Books WHERE book_id = 1;
 
 
 INSERT INTO Borrowing (member_id, book_id) VALUES (2, 1);
SET @bid = LAST_INSERT_ID();

-- Step 3: check the new record
SELECT borrowing_id, member_id, book_id, borrow_date, due_date, return_date, status,
       borrow_date = CURDATE()                            AS borrow_is_today,
       due_date = DATE_ADD(borrow_date, INTERVAL 14 DAY)  AS due_is_plus_14
FROM Borrowing WHERE borrowing_id = @bid;

-- Step 4: quantity after
SELECT book_id, title, quantity FROM Books WHERE book_id = 1;

-- Postcondition: appears in the view
SELECT * FROM vw_currently_borrowed WHERE borrowing_id = @bid;
 
-- Borrowing by Member ID
-- SELECT * FROM Borrowing WHERE member_id = 1;
-- Borrowing by Book ID
-- SELECT * FROM Borrowing WHERE book_id = 1;
-- Overdue books
-- SELECT * FROM vw_overdue_books;
-- Currently borrowed books
-- SELECT * FROM vw_currently_borrowed;