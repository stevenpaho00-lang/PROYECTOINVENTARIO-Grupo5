USE master;
GO

IF DB_ID('CatalogoTecnicos') IS NULL
    CREATE DATABASE CatalogoTecnicos;
GO

USE CatalogoTecnicos;
GO

IF OBJECT_ID('dbo.TECNICOS', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.TECNICOS (
        TECNICOID INT IDENTITY(1,1) PRIMARY KEY,
        NOMBRE NVARCHAR(100) NOT NULL,
        ESPECIALIDAD NVARCHAR(100) NOT NULL
    );
END;
GO

-- Registros de ejemplo

INSERT INTO dbo.TECNICOS (NOMBRE, ESPECIALIDAD)
SELECT NOMBRE, ESPECIALIDAD
FROM (VALUES
    (N'Steven Padilla', N'Hardware'),
    (N'Fabio Murillo', N'Software'),
    (N'Anthony Fallas', N'Redes'),
    (N'Washington Ortega', N'Soporte técnico'),
    (N'Lionel Messi', N'Inteligencia artificial'),
    (N'Cristiano Ronaldo', N'Reparación de celulares'),
    (N'Kylian Mbappé', N'Mantenimiento preventivo'),
    (N'Erling Haaland', N'Reparación de computadoras'),
    (N'Luka Modric', N'Sistemas operativos'),
    (N'Toni Kroos', N'Seguridad informática')
) AS Datos(NOMBRE, ESPECIALIDAD)
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.TECNICOS AS T
    WHERE T.NOMBRE = Datos.NOMBRE
    AND T.ESPECIALIDAD = Datos.ESPECIALIDAD
);
GO

SELECT * FROM dbo.TECNICOS
ORDER BY TECNICOID;
GO
