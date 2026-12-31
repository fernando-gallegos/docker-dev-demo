-- Datos semilla repetibles: se puede ejecutar N veces sin duplicar filas.
IF DB_ID(N'DemoApp') IS NULL CREATE DATABASE DemoApp;
GO
USE DemoApp;
GO
IF OBJECT_ID(N'dbo.Customers', N'U') IS NULL
CREATE TABLE dbo.Customers (
    Id    INT IDENTITY(1,1) PRIMARY KEY,
    Email NVARCHAR(200) NOT NULL UNIQUE,
    Name  NVARCHAR(200) NOT NULL
);
IF OBJECT_ID(N'dbo.Products', N'U') IS NULL
CREATE TABLE dbo.Products (
    Id    INT IDENTITY(1,1) PRIMARY KEY,
    Sku   NVARCHAR(50)  NOT NULL UNIQUE,
    Name  NVARCHAR(200) NOT NULL,
    Price DECIMAL(10,2) NOT NULL
);
GO
MERGE dbo.Customers AS t
USING (VALUES
  (N'ana@example.com',  N'Ana Demo'),
  (N'luis@example.com', N'Luis Demo'),
  (N'mia@example.com',  N'Mia Demo')
) AS s(Email, Name) ON t.Email = s.Email
WHEN MATCHED THEN UPDATE SET Name = s.Name
WHEN NOT MATCHED THEN INSERT (Email, Name) VALUES (s.Email, s.Name);

MERGE dbo.Products AS t
USING (VALUES
  (N'SKU-001', N'Widget',  9.99),
  (N'SKU-002', N'Gadget', 19.50),
  (N'SKU-003', N'Gizmo',  4.25)
) AS s(Sku, Name, Price) ON t.Sku = s.Sku
WHEN MATCHED THEN UPDATE SET Name = s.Name, Price = s.Price
WHEN NOT MATCHED THEN INSERT (Sku, Name, Price) VALUES (s.Sku, s.Name, s.Price);
GO
