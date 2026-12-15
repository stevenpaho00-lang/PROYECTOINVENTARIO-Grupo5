USE CatalogoTecnicos;
GO

INSERT INTO TECNICOS (NOMBRE, ESPECIALIDAD)
VALUES
(N'Steven Padilla', N'Hardware'),
(N'Fabio Murillo', N'Software'),
(N'Anthony Fallas', N'Redes'),
(N'Washington Ortega', N'Soporte técnico'),
(N'Lionel Messi', N'Inteligencia artificial'),
(N'Cristiano Ronaldo', N'Reparación de celulares'),
(N'Kylian Mbappé', N'Mantenimiento preventivo'),
(N'Erling Haaland', N'Reparación de computadoras'),
(N'Luka Modric', N'Sistemas operativos'),
(N'Toni Kroos', N'Seguridad informática');
GO

SELECT * FROM TECNICOS
ORDER BY TECNICOID;
GO