USE master;
GO

IF EXISTS (
    SELECT 1
    FROM sys.databases
    WHERE name = 'SupplyChainWarehouse'
)
BEGIN
    ALTER DATABASE SupplyChainWarehouse
    SET SINGLE_USER WITH ROLLBACK IMMEDIATE;

    DROP DATABASE SupplyChainWarehouse;
END;
GO

CREATE DATABASE SupplyChainWarehouse;
GO

USE SupplyChainWarehouse;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'bronze'
)
BEGIN
    EXEC('CREATE SCHEMA bronze');
END;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'silver'
)
BEGIN
    EXEC('CREATE SCHEMA silver');
END;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'gold'
)
BEGIN
    EXEC('CREATE SCHEMA gold');
END;
GO
