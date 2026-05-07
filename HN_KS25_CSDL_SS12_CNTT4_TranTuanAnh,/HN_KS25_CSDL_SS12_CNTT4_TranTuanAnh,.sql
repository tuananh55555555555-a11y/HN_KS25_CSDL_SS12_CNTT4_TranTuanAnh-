CREATE DATABASE QLThuVien;
USE QLThuVien;

CREATE TABLE Category (
    CategoryID VARCHAR(5) PRIMARY KEY NOT NULL,
    CategoryName VARCHAR(50) NOT NULL
);

CREATE TABLE Book (
    BookID VARCHAR(6) PRIMARY KEY NOT NULL,
    Title VARCHAR(100) NOT NULL,
    Author VARCHAR(50) NOT NULL,
    PublishYear INT NOT NULL,
    CategoryID VARCHAR(5) NOT NULL,
    FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
);

CREATE TABLE Reader (
    ReaderID VARCHAR(6) PRIMARY KEY NOT NULL,
    FullName VARCHAR(50) NOT NULL,
    Gender VARCHAR(10) NOT NULL,
    Phone VARCHAR(15) NOT NULL
);

CREATE TABLE Borrow (
    ReaderID VARCHAR(6) NOT NULL,
    BookID VARCHAR(6) NOT NULL,
    BorrowDate DATE NOT NULL,
    ReturnDate DATE,
    FineAmount DECIMAL(8,2) NOT NULL,
    PRIMARY KEY (ReaderID, BookID),
    FOREIGN KEY (ReaderID) REFERENCES Reader(ReaderID),
    FOREIGN KEY (BookID) REFERENCES Book(BookID)
);

CREATE VIEW ViewBookBasic AS
SELECT B.BookID, B.Title, C.CategoryName
FROM Book B
JOIN Category C ON B.CategoryID = C.CategoryID;

SELECT * FROM ViewBookBasic;

CREATE INDEX idxTitle ON Book(Title);

DELIMITER //
CREATE PROCEDURE GetScienceBooks()
BEGIN
    SELECT B.BookID, B.Title, B.Author, B.PublishYear, C.CategoryName
    FROM Book B
    JOIN Category C ON B.CategoryID = C.CategoryID
    WHERE C.CategoryName = 'Science';
END //
DELIMITER ;

CALL GetScienceBooks();

CREATE VIEW ViewBookCountByCategory AS
SELECT C.CategoryName, COUNT(B.BookID) AS TotalBooks
FROM Category C
LEFT JOIN Book B ON C.CategoryID = B.CategoryID
GROUP BY C.CategoryName;

SELECT * FROM ViewBookCountByCategory
ORDER BY TotalBooks DESC
LIMIT 1;

DELIMITER //
CREATE PROCEDURE GetMostBorrowedBook(IN varCategoryID VARCHAR(5))
BEGIN
    SELECT B.BookID, B.Title, COUNT(*) AS TotalBorrow
    FROM Borrow BR
    JOIN Book B ON BR.BookID = B.BookID
    WHERE B.CategoryID = varCategoryID
    GROUP BY B.BookID, B.Title
    ORDER BY TotalBorrow DESC
    LIMIT 1;
END //
DELIMITER ;

CALL GetMostBorrowedBook('C0001');

CREATE VIEW ViewScienceBorrow AS
SELECT BR.ReaderID, BR.BookID, BR.BorrowDate, BR.ReturnDate, BR.FineAmount
FROM Borrow BR
JOIN Book B ON BR.BookID = B.BookID
JOIN Category C ON B.CategoryID = C.CategoryID
WHERE C.CategoryName = 'Science'
WITH CHECK OPTION;

DELIMITER //
CREATE PROCEDURE UpdateFineScience(
    IN varReaderID VARCHAR(6),
    IN varBookID VARCHAR(6),
    INOUT inoutFineAmount DECIMAL(8,2)
)
BEGIN
    IF inoutFineAmount > 500000 THEN
        SET inoutFineAmount = 500000;
    END IF;

    UPDATE ViewScienceBorrow
    SET FineAmount = inoutFineAmount
    WHERE ReaderID = varReaderID
    AND BookID = varBookID;
END //
DELIMITER ;

SET @fine := 600000;

CALL UpdateFineScience('R0001', 'B0001', @fine);

SELECT @fine;

SELECT * FROM ViewScienceBorrow;