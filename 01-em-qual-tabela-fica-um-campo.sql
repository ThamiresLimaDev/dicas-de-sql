/*
  Script 01
  Em qual tabela ou view fica um campo (SQL Server)

  Você sabe o nome do campo, mas não sabe em quais tabelas ou views ele existe.
  O script procura o nome em todos os esquemas e mostra onde ele está,
  o tipo do dado, o tamanho e se aceita nulo.

  Como usar: troque o nome na primeira linha e rode.
  Ele procura por parte do nome. Para buscar o nome exato, troque o LIKE por =.
  Compatível com SQL Server 2012 ou mais novo.
*/

DECLARE @Campo SYSNAME = N'Digite o nome do campo aqui';

SELECT s.Name  AS Esquema,
       o.Name  AS Objeto,
       CASE o.Type WHEN 'U' THEN 'Tabela' ELSE 'View' END AS TipoObjeto,
       c.Name  AS Campo,
       ty.Name AS TipoDado,
       CASE
           WHEN ty.Name IN ('varchar', 'char', 'varbinary', 'binary')
               THEN CASE WHEN c.Max_Length = -1 THEN 'MAX' ELSE CAST(c.Max_Length AS VARCHAR(10)) END
           WHEN ty.Name IN ('nvarchar', 'nchar')
               THEN CASE WHEN c.Max_Length = -1 THEN 'MAX' ELSE CAST(c.Max_Length / 2 AS VARCHAR(10)) END
           WHEN ty.Name IN ('decimal', 'numeric')
               THEN CAST(c.[Precision] AS VARCHAR(10)) + ',' + CAST(c.[Scale] AS VARCHAR(10))
           ELSE ''
       END AS Tamanho,
       CASE WHEN c.Is_Nullable = 1 THEN 'Sim' ELSE 'Não' END AS AceitaNulo
FROM sys.Columns c
JOIN sys.Objects o  ON o.Object_Id = c.Object_Id
JOIN sys.Schemas s  ON s.Schema_Id = o.Schema_Id
JOIN sys.Types   ty ON ty.User_Type_Id = c.User_Type_Id
WHERE o.Type IN ('U', 'V')
  AND c.Name LIKE N'%' + @Campo + N'%'
ORDER BY s.Name, o.Name, c.Name;
