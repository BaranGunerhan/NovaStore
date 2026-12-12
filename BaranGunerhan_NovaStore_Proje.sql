--Bölüm 1 Veritabaný Oluþturma
CREATE DATABASE NovaStoreDB;
GO

USE NovaStoreDB;
GO

--Bolüm 1 Tablo Oluþturma
CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL
);

CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    Price DECIMAL(10,2),
    Stock INT DEFAULT 0,
    CategoryID INT,

    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);

CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(50),
    City VARCHAR(20),
    Email VARCHAR(100) UNIQUE
);

CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT,
    OrderDate DATETIME DEFAULT GETDATE(),
    TotalAmount DECIMAL(10,2),

    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

CREATE TABLE OrderDetails (
    DetailID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT,
    ProductID INT,
    Quantity INT,

    CONSTRAINT FK_OrderDetails_Orders FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),

    CONSTRAINT FK_OrderDetails_Products FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

--Bölüm 2 Görev 1(Kategori Ekleme)
INSERT INTO Categories (CategoryName)
VALUES
('Elektronik'),
('Bilgisayar'),
('Telefon'),
('Ev ve Yaþam'),
('Giyim');

--Bölüm 2 Görev 2(Ürün Ekleme)
INSERT INTO Products (ProductName, Price, Stock, CategoryID)
VALUES
('Televizyon', 15000.00, 20, 1),
('Kulaklýk', 1200.00, 50, 1),
('Laptop', 25000.00, 15, 2),
('Klavye', 850.00, 40, 2),
('Akýllý Telefon', 18000.00, 25, 3),
('Þarj Aleti', 450.00, 60, 3),
('Kahve Makinesi', 3500.00, 12, 4),
('Elektrikli Süpürge', 6000.00, 18, 4),
('Tiþört', 500.00, 100, 5),
('Mont', 2500.00, 30, 5);

--Bölüm 2 Görev 3(Müþteri Ekleme)
INSERT INTO Customers (FullName, City, Email)
VALUES
('Ahmet Yýlmaz', 'Ýstanbul', 'ahmet@gmail.com'),
('Mehmet Demir', 'Ankara', 'mehmet@gmail.com'),
('Ayþe Kaya', 'Ýzmir', 'ayse@gmail.com'),
('Fatma Çelik', 'Bursa', 'fatma@gmail.com'),
('Mustafa Þahin', 'Antalya', 'mustafa@gmail.com');

--Bölüm 2 Görev 4.1(Sipariþ Ekleme)
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount)
VALUES
(1, '2026-01-05', 15000.00),
(2, '2026-01-12', 26700.00),
(3, '2026-01-20', 20100.00),
(4, '2026-02-03', 7000.00),
(5, '2026-02-10', 18500.00),
(1, '2026-02-18', 28600.00),
(2, '2026-03-01', 36000.00),
(3, '2026-03-15', 8200.00),
(4, '2026-04-02', 4500.00),
(5, '2026-04-20', 36000.00);

--Bölüm 2 Görev 4.2(Sipariþ Detayý ekleme)
INSERT INTO OrderDetails (OrderID, ProductID, Quantity)
VALUES
(1, 1, 1),
(2, 3, 1),
(2, 4, 2),
(3, 5, 1),
(3, 6, 2),
(3, 2, 1),
(4, 7, 2),
(5, 9, 2),
(5, 10, 1),
(5, 1, 1),
(6, 2, 3),
(6, 3, 1),
(7, 5, 2),
(8, 4, 1),
(8, 6, 3),
(8, 8, 1),
(9, 7, 1),
(9, 9, 2),
(10, 8, 1),
(10, 10, 2),
(10, 3, 1);

--Bölüm 3 Temel Listeleme
SELECT ProductName, Stock FROM Products WHERE Stock < 20 ORDER BY Stock DESC;

--Bölüm 3 Veri Birleþtirme
SELECT
    C.FullName, C.City, O.OrderDate, O.TotalAmount
FROM Customers C 
  INNER JOIN Orders O ON C.CustomerID = O.CustomerID ORDER BY O.OrderDate;

--Bölüm 3 Çoklu Veri Birleþtirme ve Detay Raporu 
SELECT P.ProductName, P.Price, C.CategoryName
FROM Customers CU
INNER JOIN Orders O
    ON CU.CustomerID = O.CustomerID
INNER JOIN OrderDetails OD
    ON O.OrderID = OD.OrderID
INNER JOIN Products P
    ON OD.ProductID = P.ProductID
INNER JOIN Categories C
    ON P.CategoryID = C.CategoryID
WHERE CU.FullName = 'Ahmet Yýlmaz';

--Bölüm 3 Gruplama ve Aggregate Fonksiyonlar
SELECT C.CategoryName, COUNT(P.ProductID) AS [Ürün Sayýsý]
FROM Categories C
LEFT JOIN Products P
    ON C.CategoryID = P.CategoryID
GROUP BY C.CategoryID, C.CategoryName
ORDER BY C.CategoryName;

--Bölüm 3 Ciro Analizi 
SELECT C.FullName, SUM(O.TotalAmount) AS [Toplam Ciro]
FROM Customers C
INNER JOIN Orders O
    ON C.CustomerID = O.CustomerID
GROUP BY C.CustomerID, C.FullName
ORDER BY SUM(O.TotalAmount) DESC;

--Bölüm 3 Zaman Analizi 
SELECT OrderID, OrderDate,DATEDIFF(DAY, OrderDate, GETDATE()) AS [Geçen Gün Sayýsý]
FROM Orders
ORDER BY OrderDate;

--Bölüm 4 View Oluþturma 
CREATE VIEW vw_SiparisOzet AS
SELECT C.FullName, O.OrderDate, P.ProductName, OD.Quantity
FROM Customers C
INNER JOIN Orders O
    ON C.CustomerID = O.CustomerID
INNER JOIN OrderDetails OD
    ON O.OrderID = OD.OrderID
INNER JOIN Products P
    ON OD.ProductID = P.ProductID;

SELECT * FROM vw_SiparisOzet;

--Bölüm 4 Yedekleme 
BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Yedek\NovaStoreDB.bak'
WITH FORMAT,
     INIT,
     NAME = 'NovaStoreDB Full Backup';