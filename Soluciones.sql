-- ==========================================
-- SOLUCIONES PARA EL LABORATORIO 01: CTEs Y TABLAS DERIVADAS
-- ==========================================

USE TSQL;
GO

-- ==========================================
-- 1. UTILIZANDO VISTAS
-- ==========================================

-- Paso 1.2
-- Escribir una sentencia SELECT para devolver las columnas productid, productname, 
-- supplierid, unitprice y discontinued de la tabla Production.Products. 
-- Filtrar para la categoría Beverages (categoryid = 1).
SELECT productid, productname, supplierid, unitprice, discontinued
FROM Production.Products
WHERE categoryid = 1;
GO


-- Paso 1.3
-- Modificar la sentencia anterior para crear la vista Production.ProductsBeverages
CREATE VIEW Production.ProductsBeverages AS
SELECT productid, productname, supplierid, unitprice, discontinued
FROM Production.Products
WHERE categoryid = 1;
GO


-- Paso 1.4
-- Escribir una sentencia SELECT de la vista Production.ProductsBeverages 
-- para supplierid = 1.
SELECT productid, productname
FROM Production.ProductsBeverages
WHERE supplierid = 1;
GO


-- Paso 1.6
-- Modificar la vista para corregir el error en la columna calculada del Paso 1.5 
-- (Se debe agregar un alias a la columna calculada, ej: AS pricetype).
ALTER VIEW Production.ProductsBeverages AS
SELECT
    productid, productname, supplierid, unitprice, discontinued,
    CASE WHEN unitprice > 100. THEN N'high' ELSE N'normal' END AS pricetype
FROM Production.Products
WHERE categoryid = 1;
GO


-- ==========================================
-- 2. UTILIZANDO TABLAS DERIVADAS
-- ==========================================

-- Paso 2.1
-- SELECT contra una tabla derivada (p) con filtros pricetype = 'high'
SELECT productid, productname
FROM (
    SELECT productid, productname, supplierid, unitprice, discontinued,
           CASE WHEN unitprice > 100. THEN N'high' ELSE N'normal' END AS pricetype
    FROM Production.Products
    WHERE categoryid = 1
) AS p
WHERE p.pricetype = N'high';
GO


-- Paso 2.2
-- Devolver custid, totalsalesamount (suma de ventas) y avgsalesamount (promedio) 
-- utilizando una tabla derivada para el total de cada orden.
SELECT custid, 
       SUM(ordertotal) AS totalsalesamount, 
       AVG(ordertotal) AS avgsalesamount
FROM (
    SELECT o.custid, o.orderid, SUM(od.qty * od.unitprice) AS ordertotal
    FROM Sales.Orders AS o
    JOIN Sales.OrderDetails AS od ON o.orderid = od.orderid
    GROUP BY o.custid, o.orderid
) AS p
GROUP BY custid;
GO


-- ==========================================
-- 3. UTILIZANDO EXPRESIONES COMUNES DE TABLA (CTEs)
-- ==========================================

-- Paso 3.1
-- Usar una CTE llamada ProductBeverages en lugar de una tabla derivada
WITH ProductBeverages AS (
    SELECT productid, productname, supplierid, unitprice, discontinued,
           CASE WHEN unitprice > 100. THEN N'high' ELSE N'normal' END AS pricetype
    FROM Production.Products
    WHERE categoryid = 1
)
SELECT productid, productname
FROM ProductBeverages
WHERE pricetype = N'high';
GO


-- Paso 3.2
-- CTE c2008 con alias de columnas externo (custid, salesamt2008) para las ventas del 2008.
WITH c2008(custid, salesamt2008) AS (
    SELECT custid, SUM(val)
    FROM Sales.OrderValues
    WHERE YEAR(orderdate) = 2008
    GROUP BY custid
)
SELECT c.custid, c.contactname, cte.salesamt2008
FROM Sales.Customers AS c
JOIN c2008 AS cte ON c.custid = cte.custid;
GO


-- ==========================================
-- 4. UTILIZANDO FUNCIONES DE TABLA EN LÍNEA (TVF)
-- ==========================================

-- Paso 4.1
-- Ventas del año 2007 usando la vista Sales.OrderValues
SELECT custid, SUM(val) AS totalsalesamount
FROM Sales.OrderValues
WHERE YEAR(orderdate) = 2007
GROUP BY custid;
GO


-- Paso 4.2
-- Crear la función en línea dbo.fnGetSalesByCustomer parametrizada por @orderyear
CREATE FUNCTION dbo.fnGetSalesByCustomer
(@orderyear AS INT) RETURNS TABLE
AS
RETURN
SELECT custid, SUM(val) AS totalsalesamount
FROM Sales.OrderValues
WHERE YEAR(orderdate) = @orderyear
GROUP BY custid;
GO


-- Paso 4.3
-- Obtener el Top 3 de productos más vendidos para el custid = 1
SELECT TOP (3) p.productid, p.productname, SUM(od.qty * od.unitprice) AS totalsalesamount
FROM Production.Products AS p
JOIN Sales.OrderDetails AS od ON p.productid = od.productid
JOIN Sales.Orders AS o ON od.orderid = o.orderid
WHERE o.custid = 1
GROUP BY p.productid, p.productname
ORDER BY totalsalesamount DESC;
GO


-- Paso 4.4
-- Crear la función dbo.fnGetTop3ProductsForCustomer parametrizada por @custid
CREATE FUNCTION dbo.fnGetTop3ProductsForCustomer
(@custid AS INT) RETURNS TABLE
AS
RETURN
SELECT TOP (3) p.productid, p.productname, SUM(od.qty * od.unitprice) AS totalsalesamount
FROM Production.Products AS p
JOIN Sales.OrderDetails AS od ON p.productid = od.productid
JOIN Sales.Orders AS o ON od.orderid = o.orderid
WHERE o.custid = @custid
GROUP BY p.productid, p.productname
ORDER BY totalsalesamount DESC;
GO


-- Paso 4.5
-- Probar la función dbo.fnGetTop3ProductsForCustomer con el cliente 1
SELECT p.productid, p.productname, p.totalsalesamount
FROM dbo.fnGetTop3ProductsForCustomer(1) AS p;
GO


-- Paso 4.6
-- Código para limpiar los cambios del laboratorio
DROP VIEW IF EXISTS Production.ProductsBeverages;
DROP FUNCTION IF EXISTS dbo.fnGetSalesByCustomer;
DROP FUNCTION IF EXISTS dbo.fnGetTop3ProductsForCustomer;
GO
