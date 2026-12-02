-- Consultas da aplicação (opções 4 e 5 do menu)

-- Junção: bolsas liberadas e a unidade onde estão, da que vence primeiro
SELECT b.numero_doacao, b.sequencial, b.componente, b.data_validade,
       u.nome AS unidade, u.cidade
FROM bolsa b
JOIN unidade u ON u.codigo = b.cod_unidade
WHERE b.situacao = 'LIBERADA'
ORDER BY b.data_validade;

-- Subconsulta + agregação: unidades com estoque liberado abaixo da média
-- (média das unidades que têm alguma bolsa liberada)
SELECT u.nome AS unidade, COUNT(*) AS bolsas_liberadas
FROM unidade u
JOIN bolsa b ON b.cod_unidade = u.codigo
WHERE b.situacao = 'LIBERADA'
GROUP BY u.codigo, u.nome
HAVING COUNT(*) < (SELECT AVG(qtd)
                   FROM (SELECT COUNT(*) AS qtd
                         FROM bolsa
                         WHERE situacao = 'LIBERADA'
                         GROUP BY cod_unidade) AS por_unidade)
ORDER BY bolsas_liberadas;
