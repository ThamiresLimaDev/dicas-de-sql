/*
  Script 02
  Procurar um valor em todas as tabelas do banco (SQL Server)

  Você tem o valor, mas não sabe em qual tabela nem em qual coluna ele está.
  O script procura em todas as colunas de texto e uniqueidentifier, de todos os esquemas,
  conta quantas vezes o valor aparece em cada coluna e devolve o SELECT pronto para ver as linhas.

  Como usar: troque o valor da primeira linha e rode.
  Cuidado: ele varre o banco inteiro. Em banco grande, rode fora do horário de pico.
  Compatível com SQL Server 2012 ou mais novo.
*/

DECLARE @Valor NVARCHAR(200) = N'Digite o valor aqui';

DECLARE @Busca NVARCHAR(210) = N'%' + @Valor + N'%';
DECLARE @Resultado TABLE (Esquema SYSNAME, Tabela SYSNAME, Coluna SYSNAME,
                          Ocorrencias INT, ConsultaPronta NVARCHAR(MAX));
DECLARE @Esquema SYSNAME, @Tabela SYSNAME, @Coluna SYSNAME,
        @Sql NVARCHAR(MAX), @Qtd INT;

DECLARE Colunas CURSOR LOCAL FAST_FORWARD FOR
    SELECT s.Name, t.Name, c.Name
    FROM sys.Columns c
    JOIN sys.Tables  t  ON t.Object_Id = c.Object_Id
    JOIN sys.Schemas s  ON s.Schema_Id = t.Schema_Id
    JOIN sys.Types   ty ON ty.User_Type_Id = c.User_Type_Id
    WHERE ty.Name = 'uniqueidentifier'
       OR (ty.Name IN ('char', 'varchar', 'nchar', 'nvarchar')
           AND (c.Max_Length = -1 OR c.Max_Length >= LEN(@Valor)));

OPEN Colunas;
FETCH NEXT FROM Colunas INTO @Esquema, @Tabela, @Coluna;

WHILE @@FETCH_STATUS = 0
BEGIN
    SET @Sql = N'SELECT @Qtd = COUNT(*) FROM ' + QUOTENAME(@Esquema) + N'.' + QUOTENAME(@Tabela)
             + N' WHERE CAST(' + QUOTENAME(@Coluna) + N' AS NVARCHAR(MAX)) LIKE @Busca';

    EXEC sp_executesql @Sql, N'@Busca NVARCHAR(210), @Qtd INT OUTPUT',
         @Busca = @Busca, @Qtd = @Qtd OUTPUT;

    IF @Qtd > 0
        INSERT INTO @Resultado VALUES (
            @Esquema, @Tabela, @Coluna, @Qtd,
            N'SELECT * FROM ' + QUOTENAME(@Esquema) + N'.' + QUOTENAME(@Tabela)
            + N' WHERE CAST(' + QUOTENAME(@Coluna) + N' AS NVARCHAR(MAX)) LIKE N'''
            + REPLACE(@Busca, N'''', N'''''') + N''';');

    FETCH NEXT FROM Colunas INTO @Esquema, @Tabela, @Coluna;
END

CLOSE Colunas;
DEALLOCATE Colunas;

SELECT * FROM @Resultado ORDER BY Ocorrencias DESC;
