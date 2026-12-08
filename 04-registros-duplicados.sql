/*
  Script 04
  Achar registros duplicados (SQL Server)

  Parte 1: quais valores se repetem.
  Agrupa pelo campo que deveria ser único e mostra só o que aparece mais de uma vez.

  Parte 2: as linhas completas de cada duplicado.
  Mostra todas as colunas das linhas repetidas, quantas vezes cada valor aparece
  e numera as cópias. A linha com Ordem = 1 é a que você manteria.

  Nas duas partes, os valores com mais duplicados aparecem primeiro.

  Como usar: troque os textos entre colchetes pelo nome da tabela e dos campos.
  Para considerar mais de um campo (ex. Nome e DataNascimento), coloque os dois
  separados por vírgula no GROUP BY e no PARTITION BY.

  Cuidados
  O GROUP BY junta os NULL num grupo só, então eles aparecem como duplicados.
  Se não quiser ver, descomente o WHERE.
  Com collation que não diferencia maiúsculas (CI), Ana, ANA e Ana com espaço
  no fim contam como o mesmo valor.
  Compatível com SQL Server 2012 ou mais novo.
*/

-------------------------------------------------------------------------------
-- Parte 1: quais valores se repetem
-------------------------------------------------------------------------------

SELECT [Digite o nome do campo aqui] AS Valor,
       COUNT(*) AS Quantidade
FROM [Digite o nome da tabela aqui]
-- WHERE [Digite o nome do campo aqui] IS NOT NULL
GROUP BY [Digite o nome do campo aqui]
HAVING COUNT(*) > 1
ORDER BY Quantidade DESC;


-------------------------------------------------------------------------------
-- Parte 2: as linhas completas de cada duplicado
-- No ORDER BY do ROW_NUMBER, use o campo que define qual cópia fica em primeiro
-- (ex. o Id ou a data de cadastro).
-------------------------------------------------------------------------------

WITH Duplicados AS (
    SELECT *,
           COUNT(*) OVER (PARTITION BY [Digite o nome do campo aqui]) AS Quantidade,
           ROW_NUMBER() OVER (PARTITION BY [Digite o nome do campo aqui]
                              ORDER BY [Digite o campo de ordem aqui]) AS Ordem
    FROM [Digite o nome da tabela aqui]
    -- WHERE [Digite o nome do campo aqui] IS NOT NULL
)
SELECT *
FROM Duplicados
WHERE Quantidade > 1
ORDER BY Quantidade DESC, [Digite o nome do campo aqui], Ordem;
