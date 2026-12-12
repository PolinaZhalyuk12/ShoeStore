/* База данных ООО «Обувь» (MS SQL Server) */
USE master;
GO
IF DB_ID(N'ShoeStore') IS NOT NULL
BEGIN
    ALTER DATABASE ShoeStore SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ShoeStore;
END
GO
CREATE DATABASE ShoeStore;
GO
USE ShoeStore;
GO

CREATE TABLE Roles (
    RoleId   INT IDENTITY(1,1) PRIMARY KEY,
    RoleName NVARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Users (
    UserId   INT IDENTITY(1,1) PRIMARY KEY,
    RoleId   INT NOT NULL,
    FullName NVARCHAR(150) NOT NULL,
    Login    NVARCHAR(100) NOT NULL UNIQUE,
    Password NVARCHAR(50)  NOT NULL,
    CONSTRAINT FK_Users_Roles FOREIGN KEY (RoleId) REFERENCES Roles(RoleId)
);

CREATE TABLE Categories (
    CategoryId   INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL UNIQUE,
    SizeRange    NVARCHAR(20)  NOT NULL
);

CREATE TABLE Manufacturers (
    ManufacturerId   INT IDENTITY(1,1) PRIMARY KEY,
    ManufacturerName NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Suppliers (
    SupplierId   INT IDENTITY(1,1) PRIMARY KEY,
    SupplierName NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Units (
    UnitId   INT IDENTITY(1,1) PRIMARY KEY,
    UnitName NVARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE Products (
    ProductId      INT IDENTITY(1,1) PRIMARY KEY,
    Article        NVARCHAR(20)  NOT NULL UNIQUE,
    ProductName    NVARCHAR(250) NOT NULL,
    UnitId         INT NOT NULL,
    Price          DECIMAL(10,2) NOT NULL,
    SupplierId     INT NOT NULL,
    ManufacturerId INT NOT NULL,
    CategoryId     INT NOT NULL,
    Discount       DECIMAL(5,2)  NOT NULL DEFAULT 0,
    Description    NVARCHAR(MAX) NULL,
    Photo          NVARCHAR(260) NULL,
    CONSTRAINT CK_Products_Price    CHECK (Price >= 0),
    CONSTRAINT CK_Products_Discount CHECK (Discount BETWEEN 0 AND 100),
    CONSTRAINT FK_Products_Units         FOREIGN KEY (UnitId)         REFERENCES Units(UnitId),
    CONSTRAINT FK_Products_Suppliers     FOREIGN KEY (SupplierId)     REFERENCES Suppliers(SupplierId),
    CONSTRAINT FK_Products_Manufacturers FOREIGN KEY (ManufacturerId) REFERENCES Manufacturers(ManufacturerId),
    CONSTRAINT FK_Products_Categories    FOREIGN KEY (CategoryId)     REFERENCES Categories(CategoryId)
);

CREATE TABLE ProductSizes (
    ProductId INT NOT NULL,
    Size      INT NOT NULL,
    Quantity  INT NOT NULL,
    CONSTRAINT PK_ProductSizes PRIMARY KEY (ProductId, Size),
    CONSTRAINT CK_ProductSizes_Size     CHECK (Size > 0),
    CONSTRAINT CK_ProductSizes_Quantity CHECK (Quantity >= 0),
    CONSTRAINT FK_ProductSizes_Products FOREIGN KEY (ProductId) REFERENCES Products(ProductId) ON DELETE CASCADE
);

CREATE TABLE PickupPoints (
    PickupPointId INT IDENTITY(1,1) PRIMARY KEY,
    Address       NVARCHAR(200) NOT NULL
);

CREATE TABLE OrderStatuses (
    StatusId   INT IDENTITY(1,1) PRIMARY KEY,
    StatusName NVARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Orders (
    OrderId       INT IDENTITY(1,1) PRIMARY KEY,
    OrderDate     DATE NOT NULL,
    DeliveryDate  DATE NOT NULL,
    PickupPointId INT NOT NULL,
    UserId        INT NOT NULL,
    ReceiveCode   INT NOT NULL,
    StatusId      INT NOT NULL,
    CONSTRAINT CK_Orders_Dates CHECK (DeliveryDate >= OrderDate),
    CONSTRAINT FK_Orders_PickupPoints  FOREIGN KEY (PickupPointId) REFERENCES PickupPoints(PickupPointId),
    CONSTRAINT FK_Orders_Users         FOREIGN KEY (UserId)        REFERENCES Users(UserId),
    CONSTRAINT FK_Orders_OrderStatuses FOREIGN KEY (StatusId)      REFERENCES OrderStatuses(StatusId)
);

CREATE TABLE OrderItems (
    OrderId   INT NOT NULL,
    ProductId INT NOT NULL,
    Quantity  INT NOT NULL,
    CONSTRAINT PK_OrderItems PRIMARY KEY (OrderId, ProductId),
    CONSTRAINT CK_OrderItems_Quantity CHECK (Quantity > 0),
    CONSTRAINT FK_OrderItems_Orders   FOREIGN KEY (OrderId)   REFERENCES Orders(OrderId) ON DELETE CASCADE,
    CONSTRAINT FK_OrderItems_Products FOREIGN KEY (ProductId) REFERENCES Products(ProductId)
);
GO

SET IDENTITY_INSERT Roles ON;
INSERT INTO Roles (RoleId, RoleName) VALUES
    (1, N'Администратор'),
    (2, N'Менеджер'),
    (3, N'Авторизированный клиент');
SET IDENTITY_INSERT Roles OFF;
GO

SET IDENTITY_INSERT Users ON;
INSERT INTO Users (UserId, RoleId, FullName, Login, Password) VALUES
    (1, 1, N'Никифорова Весения Николаевна', N'94d5ous@gmail.com', N'uzWC67'),
    (2, 1, N'Сазонов Руслан Германович', N'uth4iz@mail.com', N'2L6KZG'),
    (3, 1, N'Одинцов Серафим Артёмович', N'yzls62@outlook.com', N'JlFRCZ'),
    (4, 2, N'Степанов Михаил Артёмович', N'1diph5e@tutanota.com', N'8ntwUp'),
    (5, 2, N'Ворсин Петр Евгеньевич', N'tjde7c@yahoo.com', N'YOyhfR'),
    (6, 2, N'Старикова Елена Павловна', N'wpmrc3do@tutanota.com', N'RSbvHv'),
    (7, 3, N'Михайлюк Анна Вячеславовна', N'5d4zbu@tutanota.com', N'rwVDh9'),
    (8, 3, N'Ситдикова Елена Анатольевна', N'ptec8ym@yahoo.com', N'LdNyos'),
    (9, 3, N'Ворсин Петр Евгеньевич', N'1qz4kw@mail.com', N'gynQMT'),
    (10, 3, N'Старикова Елена Павловна', N'4np6se@mail.com', N'AtnDjr');
SET IDENTITY_INSERT Users OFF;
GO

SET IDENTITY_INSERT Categories ON;
INSERT INTO Categories (CategoryId, CategoryName, SizeRange) VALUES
    (1, N'Женская обувь', N'36-41'),
    (2, N'Мужская обувь', N'40-45');
SET IDENTITY_INSERT Categories OFF;
GO

SET IDENTITY_INSERT Manufacturers ON;
INSERT INTO Manufacturers (ManufacturerId, ManufacturerName) VALUES
    (1, N'Kari'),
    (2, N'Marco Tozzi'),
    (3, N'Рос'),
    (4, N'Rieker'),
    (5, N'Alessio Nesca'),
    (6, N'CROSBY');
SET IDENTITY_INSERT Manufacturers OFF;
GO

SET IDENTITY_INSERT Suppliers ON;
INSERT INTO Suppliers (SupplierId, SupplierName) VALUES
    (1, N'Kari'),
    (2, N'Обувь для вас');
SET IDENTITY_INSERT Suppliers OFF;
GO

SET IDENTITY_INSERT Units ON;
INSERT INTO Units (UnitId, UnitName) VALUES
    (1, N'шт.');
SET IDENTITY_INSERT Units OFF;
GO

SET IDENTITY_INSERT Products ON;
INSERT INTO Products (ProductId, Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, Description, Photo) VALUES
    (1, N'А112Т4', N'Ботинки', 1, 4990, 1, 1, 1, 3, N'Женские Ботинки демисезонные kari', N'Images/products/1.jpg'),
    (2, N'F635R4', N'Ботинки', 1, 3244, 2, 2, 1, 2, N'Ботинки Marco Tozzi женские демисезонные, размер 39, цвет бежевый', N'Images/products/2.jpg'),
    (3, N'H782T5', N'Туфли', 1, 4499, 1, 1, 2, 4, N'Туфли kari мужские классика MYZ21AW-450A, размер 43, цвет: черный', N'Images/products/3.jpg'),
    (4, N'G783F5', N'Ботинки', 1, 5900, 1, 3, 2, 2, N'Мужские ботинки Рос-Обувь кожаные с натуральным мехом', N'Images/products/4.jpg'),
    (5, N'J384T6', N'Ботинки', 1, 3800, 2, 4, 2, 2, N'B3430/14 Полуботинки мужские Rieker', N'Images/products/5.jpg'),
    (6, N'D572U8', N'Кроссовки', 1, 4100, 2, 3, 2, 3, N'129615-4 Кроссовки мужские', N'Images/products/6.jpg'),
    (7, N'F572H7', N'Туфли', 1, 2700, 1, 2, 1, 2, N'Туфли Marco Tozzi женские летние, размер 39, цвет черный', N'Images/products/7.jpg'),
    (8, N'D329H3', N'Полуботинки', 1, 1890, 2, 5, 1, 4, N'Полуботинки Alessio Nesca женские 3-30797-47, размер 37, цвет: бордовый', N'Images/products/8.jpg'),
    (9, N'B320R5', N'Туфли', 1, 4300, 1, 4, 1, 2, N'Туфли Rieker женские демисезонные, размер 41, цвет коричневый', N'Images/products/9.jpg'),
    (10, N'G432E4', N'Туфли', 1, 2800, 1, 1, 1, 3, N'Туфли kari женские TR-YR-413017, размер 37, цвет: черный', N'Images/products/10.jpg'),
    (11, N'S213E3', N'Полуботинки', 1, 2156, 2, 6, 2, 3, N'407700/01-01 Полуботинки мужские CROSBY', NULL),
    (12, N'E482R4', N'Полуботинки', 1, 1800, 1, 1, 1, 2, N'Полуботинки kari женские MYZ20S-149, размер 41, цвет: черный', NULL),
    (13, N'S634B5', N'Кеды', 1, 5500, 2, 6, 2, 3, N'Кеды Caprice мужские демисезонные, размер 42, цвет черный', NULL),
    (14, N'K345R4', N'Полуботинки', 1, 2100, 2, 6, 2, 2, N'407700/01-02 Полуботинки мужские CROSBY', NULL),
    (15, N'O754F4', N'Туфли', 1, 5400, 2, 4, 1, 4, N'Туфли женские демисезонные Rieker артикул 55073-68/37', NULL),
    (16, N'G531F4', N'Ботинки', 1, 6600, 1, 1, 1, 12, N'Ботинки женские зимние ROMER арт. 893167-01 Черный', NULL),
    (17, N'J542F5', N'Тапочки', 1, 500, 1, 1, 2, 13, N'Тапочки мужские Арт.70701-55-67син р.41', NULL),
    (18, N'B431R5', N'Ботинки', 1, 2700, 2, 4, 2, 2, N'Мужские кожаные ботинки/мужские ботинки', NULL),
    (19, N'P764G4', N'Туфли', 1, 6800, 1, 6, 1, 15, N'Туфли женские, ARGO, размер 38', N'Images/products/11.jpg'),
    (20, N'C436G5', N'Ботинки', 1, 10200, 1, 5, 1, 15, N'Ботинки женские, ARGO, размер 40', NULL),
    (21, N'F427R5', N'Ботинки', 1, 11800, 2, 4, 1, 15, N'Ботинки на молнии с декоративной пряжкой FRAU', NULL),
    (22, N'N457T5', N'Полуботинки', 1, 4600, 1, 6, 1, 3, N'Полуботинки Ботинки черные зимние, мех', NULL),
    (23, N'D364R4', N'Туфли', 1, 12400, 1, 1, 1, 16, N'Туфли Luiza Belly женские Kate-lazo черные из натуральной замши', NULL),
    (24, N'S326R5', N'Тапочки', 1, 9900, 2, 6, 2, 17, N'Мужские кожаные тапочки "Профиль С.Дали"', NULL),
    (25, N'L754R4', N'Полуботинки', 1, 1700, 1, 1, 1, 2, N'Полуботинки kari женские WB2020SS-26, размер 38, цвет: черный', NULL),
    (26, N'M542T5', N'Кроссовки', 1, 2800, 2, 4, 2, 18, N'Кроссовки мужские TOFA', NULL),
    (27, N'D268G5', N'Туфли', 1, 4399, 2, 4, 1, 3, N'Туфли Rieker женские демисезонные, размер 36, цвет коричневый', NULL),
    (28, N'T324F5', N'Сапоги', 1, 4699, 1, 6, 1, 2, N'Сапоги замша Цвет: синий', N'Images/products/12.jpg'),
    (29, N'K358H6', N'Тапочки', 1, 599, 1, 4, 2, 20, N'Тапочки мужские син р.41', NULL),
    (30, N'H535R5', N'Ботинки', 1, 2300, 2, 4, 1, 2, N'Женские Ботинки демисезонные', NULL);
SET IDENTITY_INSERT Products OFF;
GO

INSERT INTO ProductSizes (ProductId, Size, Quantity) VALUES
    (1, 37, 2),
    (1, 38, 4),
    (2, 38, 5),
    (2, 39, 8),
    (3, 42, 2),
    (3, 43, 3),
    (4, 41, 3),
    (4, 42, 5),
    (5, 42, 6),
    (5, 43, 10),
    (6, 41, 2),
    (6, 44, 4),
    (7, 38, 6),
    (7, 39, 8),
    (8, 37, 4),
    (9, 40, 2),
    (9, 41, 4),
    (10, 37, 10),
    (10, 38, 5),
    (11, 41, 3),
    (11, 42, 3),
    (12, 40, 6),
    (12, 41, 8),
    (13, 42, 0),
    (14, 43, 3),
    (15, 37, 9),
    (15, 38, 9),
    (16, 38, 4),
    (16, 39, 5),
    (17, 41, 0),
    (18, 42, 5),
    (19, 38, 10),
    (19, 39, 5),
    (20, 39, 4),
    (20, 40, 5),
    (21, 37, 5),
    (21, 38, 6),
    (22, 38, 6),
    (22, 39, 7),
    (23, 37, 5),
    (24, 42, 7),
    (24, 43, 8),
    (25, 38, 7),
    (26, 42, 3),
    (27, 36, 6),
    (27, 37, 6),
    (28, 38, 5),
    (29, 41, 2),
    (30, 37, 3),
    (30, 38, 4);
GO

SET IDENTITY_INSERT PickupPoints ON;
INSERT INTO PickupPoints (PickupPointId, Address) VALUES
    (1, N'420151, г. Лесной, ул. Вишневая, 32'),
    (2, N'125061, г. Лесной, ул. Подгорная, 8'),
    (3, N'630370, г. Лесной, ул. Шоссейная, 24'),
    (4, N'400562, г. Лесной, ул. Зеленая, 32'),
    (5, N'614510, г. Лесной, ул. Маяковского, 47'),
    (6, N'410542, г. Лесной, ул. Светлая, 46'),
    (7, N'620839, г. Лесной, ул. Цветочная, 8'),
    (8, N'443890, г. Лесной, ул. Коммунистическая, 1'),
    (9, N'603379, г. Лесной, ул. Спортивная, 46'),
    (10, N'603721, г. Лесной, ул. Гоголя, 41'),
    (11, N'410172, г. Лесной, ул. Северная, 13'),
    (12, N'614611, г. Лесной, ул. Молодежная, 50'),
    (13, N'454311, г. Лесной, ул. Новая, 19'),
    (14, N'660007, г. Лесной, ул. Октябрьская, 19'),
    (15, N'603036, г. Лесной, ул. Садовая, 4'),
    (16, N'394060, г. Лесной, ул. Фрунзе, 43'),
    (17, N'410661, г. Лесной, ул. Школьная, 50'),
    (18, N'625590, г. Лесной, ул. Коммунистическая, 20'),
    (19, N'625683, г. Лесной, ул. 8 Марта'),
    (20, N'450983, г. Лесной, ул. Комсомольская, 26'),
    (21, N'394782, г. Лесной, ул. Чехова, 3'),
    (22, N'603002, г. Лесной, ул. Дзержинского, 28'),
    (23, N'450558, г. Лесной, ул. Набережная, 30'),
    (24, N'344288, г. Лесной, ул. Чехова, 1'),
    (25, N'614164, г. Лесной, ул. Степная, 30'),
    (26, N'394242, г. Лесной, ул. Коммунистическая, 43'),
    (27, N'660540, г. Лесной, ул. Солнечная, 25'),
    (28, N'125837, г. Лесной, ул. Шоссейная, 40'),
    (29, N'125703, г. Лесной, ул. Партизанская, 49'),
    (30, N'625283, г. Лесной, ул. Победы, 46'),
    (31, N'614753, г. Лесной, ул. Полевая, 35'),
    (32, N'426030, г. Лесной, ул. Маяковского, 44'),
    (33, N'450375, г. Лесной, ул. Клубная, 44'),
    (34, N'625560, г. Лесной, ул. Некрасова, 12'),
    (35, N'630201, г. Лесной, ул. Комсомольская, 17'),
    (36, N'190949, г. Лесной, ул. Мичурина, 26');
SET IDENTITY_INSERT PickupPoints OFF;
GO

SET IDENTITY_INSERT OrderStatuses ON;
INSERT INTO OrderStatuses (StatusId, StatusName) VALUES
    (1, N'Завершен'),
    (2, N'Новый');
SET IDENTITY_INSERT OrderStatuses OFF;
GO

SET IDENTITY_INSERT Orders ON;
INSERT INTO Orders (OrderId, OrderDate, DeliveryDate, PickupPointId, UserId, ReceiveCode, StatusId) VALUES
    (1, N'2025-02-27', N'2025-04-20', 1, 4, 901, 1),
    (2, N'2022-09-28', N'2025-04-21', 11, 1, 902, 1),
    (3, N'2025-03-21', N'2025-04-22', 2, 2, 903, 1),
    (4, N'2025-02-20', N'2025-04-23', 11, 3, 904, 1),
    (5, N'2025-03-17', N'2025-04-24', 2, 4, 905, 1),
    (6, N'2025-03-01', N'2025-04-25', 15, 1, 906, 1),
    (7, N'2025-02-28', N'2025-04-26', 3, 2, 907, 1),
    (8, N'2025-03-31', N'2025-04-27', 19, 3, 908, 2),
    (9, N'2025-04-02', N'2025-04-28', 5, 4, 909, 2),
    (10, N'2025-04-03', N'2025-04-29', 19, 4, 910, 2);
SET IDENTITY_INSERT Orders OFF;
GO

INSERT INTO OrderItems (OrderId, ProductId, Quantity) VALUES
    (1, 1, 2),
    (1, 2, 2),
    (2, 3, 1),
    (2, 4, 1),
    (3, 5, 10),
    (3, 6, 10),
    (4, 7, 5),
    (4, 8, 4),
    (5, 1, 2),
    (5, 2, 2),
    (6, 3, 1),
    (6, 4, 1),
    (7, 5, 10),
    (7, 6, 10),
    (8, 7, 5),
    (8, 8, 4),
    (9, 9, 5),
    (9, 10, 1),
    (10, 11, 5),
    (10, 12, 5);
GO
