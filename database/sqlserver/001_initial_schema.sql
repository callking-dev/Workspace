USE [master];
GO

IF DB_ID(N'PortfolioDb') IS NULL
BEGIN
    EXEC(N'CREATE DATABASE [PortfolioDb]');
END;
GO

USE [PortfolioDb];
GO

IF SCHEMA_ID(N'portfolio') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA [portfolio]');
END;
GO

IF OBJECT_ID(N'portfolio.SchemaVersions', N'U') IS NULL
BEGIN
    CREATE TABLE [portfolio].[SchemaVersions]
    (
        [Version] varchar(50) NOT NULL,
        [Description] nvarchar(200) NOT NULL,
        [AppliedAtUtc] datetime2(3) NOT NULL CONSTRAINT [DF_SchemaVersions_AppliedAtUtc] DEFAULT SYSUTCDATETIME(),
        CONSTRAINT [PK_SchemaVersions] PRIMARY KEY ([Version])
    );
END;
GO

IF OBJECT_ID(N'portfolio.Products', N'U') IS NULL
BEGIN
    CREATE TABLE [portfolio].[Products]
    (
        [Id] int IDENTITY(1, 1) NOT NULL,
        [Name] nvarchar(120) NOT NULL,
        [Category] nvarchar(80) NOT NULL,
        [Price] decimal(18, 2) NOT NULL,
        [Stock] int NOT NULL,
        [CreatedAtUtc] datetime2(3) NOT NULL CONSTRAINT [DF_Products_CreatedAtUtc] DEFAULT SYSUTCDATETIME(),
        [UpdatedAtUtc] datetime2(3) NULL,
        CONSTRAINT [PK_Products] PRIMARY KEY CLUSTERED ([Id]),
        CONSTRAINT [CK_Products_Name_NotBlank] CHECK (LEN(LTRIM(RTRIM([Name]))) > 0),
        CONSTRAINT [CK_Products_Price_NonNegative] CHECK ([Price] >= 0),
        CONSTRAINT [CK_Products_Stock_NonNegative] CHECK ([Stock] >= 0)
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Products_Category' AND object_id = OBJECT_ID(N'portfolio.Products'))
BEGIN
    CREATE INDEX [IX_Products_Category]
        ON [portfolio].[Products] ([Category], [Name])
        INCLUDE ([Price], [Stock]);
END;
GO

IF OBJECT_ID(N'portfolio.Tasks', N'U') IS NULL
BEGIN
    CREATE TABLE [portfolio].[Tasks]
    (
        [Id] int IDENTITY(1, 1) NOT NULL,
        [Title] nvarchar(120) NOT NULL,
        [Completed] bit NOT NULL CONSTRAINT [DF_Tasks_Completed] DEFAULT 0,
        [CreatedAtUtc] datetime2(3) NOT NULL CONSTRAINT [DF_Tasks_CreatedAtUtc] DEFAULT SYSUTCDATETIME(),
        [UpdatedAtUtc] datetime2(3) NULL,
        CONSTRAINT [PK_Tasks] PRIMARY KEY CLUSTERED ([Id]),
        CONSTRAINT [CK_Tasks_Title_NotBlank] CHECK (LEN(LTRIM(RTRIM([Title]))) > 0)
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Tasks_Completed_CreatedAtUtc' AND object_id = OBJECT_ID(N'portfolio.Tasks'))
BEGIN
    CREATE INDEX [IX_Tasks_Completed_CreatedAtUtc]
        ON [portfolio].[Tasks] ([Completed], [CreatedAtUtc] DESC)
        INCLUDE ([Title]);
END;
GO

CREATE OR ALTER PROCEDURE [portfolio].[usp_Product_List]
    @Category nvarchar(80) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [Id], [Name], [Category], [Price], [Stock]
    FROM [portfolio].[Products]
    WHERE @Category IS NULL OR [Category] = @Category
    ORDER BY [Id];
END;
GO

CREATE OR ALTER PROCEDURE [portfolio].[usp_Product_Get]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [Id], [Name], [Category], [Price], [Stock]
    FROM [portfolio].[Products]
    WHERE [Id] = @Id;
END;
GO

CREATE OR ALTER PROCEDURE [portfolio].[usp_Product_Create]
    @Name nvarchar(120),
    @Category nvarchar(80),
    @Price decimal(18, 2),
    @Stock int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    INSERT INTO [portfolio].[Products] ([Name], [Category], [Price], [Stock])
    VALUES (LTRIM(RTRIM(@Name)), LTRIM(RTRIM(@Category)), @Price, @Stock);

    DECLARE @Id int = CONVERT(int, SCOPE_IDENTITY());
    EXEC [portfolio].[usp_Product_Get] @Id = @Id;
END;
GO

CREATE OR ALTER PROCEDURE [portfolio].[usp_Product_Update]
    @Id int,
    @Name nvarchar(120),
    @Category nvarchar(80),
    @Price decimal(18, 2),
    @Stock int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    UPDATE [portfolio].[Products]
    SET [Name] = LTRIM(RTRIM(@Name)),
        [Category] = LTRIM(RTRIM(@Category)),
        [Price] = @Price,
        [Stock] = @Stock,
        [UpdatedAtUtc] = SYSUTCDATETIME()
    WHERE [Id] = @Id;

    EXEC [portfolio].[usp_Product_Get] @Id = @Id;
END;
GO

CREATE OR ALTER PROCEDURE [portfolio].[usp_Product_Delete]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [portfolio].[Products]
    WHERE [Id] = @Id;

    SELECT CONVERT(int, @@ROWCOUNT) AS [RowsAffected];
END;
GO

CREATE OR ALTER PROCEDURE [portfolio].[usp_Task_List]
    @Completed bit = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [Id], [Title], [Completed]
    FROM [portfolio].[Tasks]
    WHERE @Completed IS NULL OR [Completed] = @Completed
    ORDER BY [Id];
END;
GO

CREATE OR ALTER PROCEDURE [portfolio].[usp_Task_Get]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [Id], [Title], [Completed]
    FROM [portfolio].[Tasks]
    WHERE [Id] = @Id;
END;
GO

CREATE OR ALTER PROCEDURE [portfolio].[usp_Task_Create]
    @Title nvarchar(120),
    @Completed bit = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    INSERT INTO [portfolio].[Tasks] ([Title], [Completed])
    VALUES (LTRIM(RTRIM(@Title)), @Completed);

    DECLARE @Id int = CONVERT(int, SCOPE_IDENTITY());
    EXEC [portfolio].[usp_Task_Get] @Id = @Id;
END;
GO

CREATE OR ALTER PROCEDURE [portfolio].[usp_Task_Update]
    @Id int,
    @Title nvarchar(120),
    @Completed bit
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    UPDATE [portfolio].[Tasks]
    SET [Title] = LTRIM(RTRIM(@Title)),
        [Completed] = @Completed,
        [UpdatedAtUtc] = SYSUTCDATETIME()
    WHERE [Id] = @Id;

    EXEC [portfolio].[usp_Task_Get] @Id = @Id;
END;
GO

CREATE OR ALTER PROCEDURE [portfolio].[usp_Task_Delete]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [portfolio].[Tasks]
    WHERE [Id] = @Id;

    SELECT CONVERT(int, @@ROWCOUNT) AS [RowsAffected];
END;
GO

IF NOT EXISTS (SELECT 1 FROM [portfolio].[Products])
BEGIN
    INSERT INTO [portfolio].[Products] ([Name], [Category], [Price], [Stock])
    VALUES
        (N'Teclado mecanico', N'Accesorios', 129.00, 18),
        (N'Base USB-C', N'Accesorios', 89.50, 7),
        (N'Monitor de 27 pulgadas', N'Pantallas', 319.00, 12);
END;

IF NOT EXISTS (SELECT 1 FROM [portfolio].[Tasks])
BEGIN
    INSERT INTO [portfolio].[Tasks] ([Title], [Completed])
    VALUES (N'Documentar la API', 0);
END;

IF NOT EXISTS (SELECT 1 FROM [portfolio].[SchemaVersions] WHERE [Version] = '001')
BEGIN
    INSERT INTO [portfolio].[SchemaVersions] ([Version], [Description])
    VALUES ('001', N'Esquema inicial de productos y tareas');
END;
GO
