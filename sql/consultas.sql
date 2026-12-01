-- =====================================================================
-- Rede de hemocentros: consultas
-- As duas primeiras são as exigidas pelo enunciado de BAN1 e vão para o app.
-- As outras respondem às perguntas do sumário executivo (bônus para a defesa).
-- =====================================================================

-- ---------------------------------------------------------------------
-- [APP] Q1. JUNÇÃO entre duas tabelas
-- Bolsas liberadas e a unidade onde estão armazenadas, da que vence primeiro.
-- ---------------------------------------------------------------------
SELECT b.numero_doacao, b.sequencial, b.componente, b.data_validade,
       u.nome AS unidade, u.cidade
FROM bolsa b
JOIN unidade u ON u.codigo = b.cod_unidade
WHERE b.situacao = 'LIBERADA'
ORDER BY b.data_validade;

-- ---------------------------------------------------------------------
-- [APP] Q2. SUBCONSULTA + AGREGAÇÃO
-- Tipos sanguíneos com estoque de hemácias liberadas ABAIXO da média por tipo.
-- Média por tipo = total de bolsas liberadas de hemácias / 8 tipos (A+, A-, B+, B-, AB+, AB-, O+, O-).
-- O LEFT JOIN com a lista dos 8 tipos faz aparecer quem tem estoque ZERO.
-- ---------------------------------------------------------------------
SELECT estoque.grupo_abo, estoque.fator_rh, estoque.qtd AS bolsas_liberadas
FROM (
    SELECT g.grupo_abo, g.fator_rh, COUNT(b.sequencial) AS qtd
    FROM (VALUES ('A','+'), ('A','-'), ('B','+'), ('B','-'),
                 ('AB','+'), ('AB','-'), ('O','+'), ('O','-')) AS g (grupo_abo, fator_rh)
    LEFT JOIN (doador d
               JOIN triagem t  ON t.cpf_doador  = d.cpf
               JOIN doacao  dc ON dc.id_triagem = t.id
               JOIN bolsa   b  ON b.numero_doacao = dc.numero
                              AND b.situacao   = 'LIBERADA'
                              AND b.componente = 'HEMACIAS')
           ON d.grupo_abo = g.grupo_abo AND d.fator_rh = g.fator_rh
    GROUP BY g.grupo_abo, g.fator_rh
) AS estoque
WHERE estoque.qtd < (SELECT COUNT(*) / 8.0
                     FROM bolsa
                     WHERE situacao = 'LIBERADA' AND componente = 'HEMACIAS')
ORDER BY estoque.qtd, estoque.grupo_abo, estoque.fator_rh;

-- ---------------------------------------------------------------------
-- Q3. Estoque liberado por unidade, componente e tipo sanguíneo
-- ---------------------------------------------------------------------
SELECT u.nome AS unidade, b.componente, d.grupo_abo, d.fator_rh, COUNT(*) AS bolsas
FROM bolsa b
JOIN unidade u  ON u.codigo = b.cod_unidade
JOIN doacao dc  ON dc.numero = b.numero_doacao
JOIN triagem t  ON t.id = dc.id_triagem
JOIN doador d   ON d.cpf = t.cpf_doador
WHERE b.situacao = 'LIBERADA'
GROUP BY u.nome, b.componente, d.grupo_abo, d.fator_rh
ORDER BY u.nome, b.componente, d.grupo_abo, d.fator_rh;

-- ---------------------------------------------------------------------
-- Q4. Bolsas liberadas que vencem nos próximos 3 dias (remanejamento)
-- ---------------------------------------------------------------------
SELECT b.numero_doacao, b.sequencial, b.componente, b.data_validade, u.nome AS unidade
FROM bolsa b
JOIN unidade u ON u.codigo = b.cod_unidade
WHERE b.situacao = 'LIBERADA'
  AND b.data_validade BETWEEN DATE '2026-11-23' AND DATE '2026-11-23' + 3;   -- no app: CURRENT_DATE

-- ---------------------------------------------------------------------
-- Q5. Doadores que poderiam doar na data de referência (RI1 a RI3)
-- não bloqueados, 16–69 anos, e intervalo desde a última doação cumprido
-- ---------------------------------------------------------------------
SELECT p.nome, d.grupo_abo, d.fator_rh, MAX(dc.data_hora)::date AS ultima_doacao
FROM doador d
JOIN pessoa p ON p.cpf = d.cpf
LEFT JOIN triagem t  ON t.cpf_doador = d.cpf
LEFT JOIN doacao  dc ON dc.id_triagem = t.id
WHERE NOT d.bloqueado
  AND EXTRACT(YEAR FROM AGE(DATE '2026-11-23', p.data_nascimento)) BETWEEN 16 AND 69
GROUP BY p.nome, d.grupo_abo, d.fator_rh, p.sexo
HAVING MAX(dc.data_hora) IS NULL
    OR MAX(dc.data_hora)::date <= DATE '2026-11-23'
                                  - CASE p.sexo WHEN 'M' THEN 60 ELSE 90 END
ORDER BY d.grupo_abo, d.fator_rh, p.nome;

-- ---------------------------------------------------------------------
-- Q6. Solicitações em aberto ou parciais: pedido x enviado por item
-- ---------------------------------------------------------------------
SELECT s.numero, h.nome AS hospital, s.urgencia, i.sequencial AS item,
       i.componente, i.grupo_abo || i.fator_rh AS tipo, i.quantidade,
       (SELECT COUNT(*) FROM envio e
        WHERE e.numero_solicitacao = i.numero_solicitacao
          AND e.sequencial_item = i.sequencial) AS enviadas
FROM solicitacao s
JOIN hospital h         ON h.cnpj = s.cnpj_hospital
JOIN item_solicitacao i ON i.numero_solicitacao = s.numero
WHERE s.situacao IN ('ABERTA', 'PARCIAL')
ORDER BY CASE s.urgencia WHEN 'EMERGENCIA' THEN 1 WHEN 'URGENCIA' THEN 2 ELSE 3 END, s.data_hora;
