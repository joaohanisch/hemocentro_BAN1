-- =====================================================================
-- Rede de hemocentros: dados de teste
-- Rodar depois de schema.sql:  psql -d hemocentro -f sql/seed.sql
-- Todos os dados são fictícios. CPFs e CNPJs são sequenciais de mentira.
-- Data de referência da história: 23/11/2026.
-- =====================================================================

BEGIN;

-- Unidades -------------------------------------------------------------
INSERT INTO unidade (nome, tipo, rua, numero, cidade, uf, telefone, capacidade_diaria) VALUES
('Hemocentro Coordenador VidaSangue', 'COORDENADOR', 'Av. Central',        '1000', 'Florianópolis', 'SC', '4830000001', 120),  -- 1
('Hemocentro Regional Norte',         'REGIONAL',    'Rua das Palmeiras',  '250',  'Joinville',     'SC', '4730000002',  80),  -- 2
('Posto de Coleta Vale',              'POSTO',       'Rua XV de Novembro', '42',   'Blumenau',      'SC', '4730000003',  30);  -- 3

-- Pessoas: profissionais (1xx) e doadores (2xx) --------------------------
INSERT INTO pessoa (cpf, nome, data_nascimento, sexo) VALUES
('00000000101', 'Ana Souza',        '1985-03-10', 'F'),  -- enfermeira E doadora (generalização compartilhada)
('00000000102', 'Bruno Lima',       '1979-07-22', 'M'),
('00000000103', 'Carla Mendes',     '1990-11-05', 'F'),
('00000000104', 'Diego Ramos',      '1988-01-30', 'M'),
('00000000105', 'Elisa Prado',      '1992-06-14', 'F'),
('00000000201', 'Fernando Alves',   '1995-02-11', 'M'),
('00000000202', 'Gabriela Costa',   '2000-08-19', 'F'),
('00000000203', 'Henrique Dias',    '1987-12-03', 'M'),
('00000000204', 'Isabela Rocha',    '1998-04-27', 'F'),
('00000000205', 'João Nunes',       '2003-09-09', 'M'),
('00000000206', 'Karina Teixeira',  '1975-01-15', 'F'),
('00000000207', 'Lucas Martins',    '1969-10-30', 'M'),
('00000000208', 'Mariana Lopes',    '2008-05-20', 'F'),
('00000000209', 'Nicolas Freitas',  '1990-03-03', 'M'),
('00000000210', 'Olívia Barros',    '1983-07-07', 'F'),
('00000000211', 'Paulo Cardoso',    '1958-12-12', 'M'),
('00000000212', 'Renata Pires',     '2001-11-11', 'F'),
('00000000213', 'Sérgio Vieira',    '1993-04-04', 'M'),
('00000000214', 'Tatiane Melo',     '1996-08-08', 'F'),
('00000000215', 'Ulisses Brandão',  '1985-02-02', 'M'),
('00000000216', 'Vítor Campos',     '1999-09-19', 'M');  -- cadastrado, nunca doou

INSERT INTO telefone_pessoa (cpf, telefone) VALUES
('00000000101', '47990000101'), ('00000000101', '4730000101'),  -- multivalorado: 2 telefones
('00000000102', '48990000102'), ('00000000103', '47990000103'),
('00000000104', '48990000104'), ('00000000105', '47990000105'),
('00000000201', '47990000201'), ('00000000202', '47990000202'),
('00000000203', '47990000203'), ('00000000204', '47990000204'),
('00000000206', '48990000206'), ('00000000207', '48990000207'),
('00000000209', '48990000209'), ('00000000209', '4830000209'),
('00000000211', '48990000211');

INSERT INTO profissional (cpf, registro_conselho, funcao, cod_unidade) VALUES
('00000000101', 'COREN-SC 123456', 'ENFERMEIRO', 2),
('00000000102', 'CRM-SC 54321',    'MEDICO',     1),
('00000000103', 'CRBM-5 7788',     'BIOMEDICO',  2),
('00000000104', 'CRT-SC 4410',     'TEC_LAB',    1),
('00000000105', 'COREN-SC 223344', 'ENFERMEIRO', 3);

INSERT INTO doador (cpf, grupo_abo, fator_rh, bloqueado, motivo_bloqueio) VALUES
('00000000101', 'O',  '-', FALSE, NULL),
('00000000201', 'O',  '+', FALSE, NULL),
('00000000202', 'A',  '+', FALSE, NULL),
('00000000203', 'O',  '-', FALSE, NULL),
('00000000204', 'B',  '+', FALSE, NULL),
('00000000205', 'A',  '-', FALSE, NULL),
('00000000206', 'AB', '+', FALSE, NULL),
('00000000207', 'O',  '+', FALSE, NULL),
('00000000208', 'A',  '+', FALSE, NULL),
('00000000209', 'B',  '-', TRUE,  'Sorologia reagente para hepatite C na doação 9'),
('00000000210', 'AB', '-', FALSE, NULL),
('00000000211', 'O',  '+', FALSE, NULL),
('00000000212', 'A',  '+', FALSE, NULL),
('00000000213', 'O',  '+', FALSE, NULL),
('00000000214', 'O',  '+', FALSE, NULL),
('00000000215', 'A',  '+', FALSE, NULL),
('00000000216', 'B',  '+', FALSE, NULL);

-- Triagens (id 1..15). Cada triagem ocorre na unidade de lotação do profissional (RI9).
INSERT INTO triagem (cpf_doador, cpf_profissional, cod_unidade, data_hora, peso,
                     pressao_sistolica, pressao_diastolica, hemoglobina, temperatura,
                     resultado, motivo_inaptidao, tipo_inaptidao) VALUES
('00000000201', '00000000101', 2, '2026-09-01 08:30', 78.0, 120, 80, 14.8, 36.5, 'APTO',   NULL, NULL),  -- 1
('00000000202', '00000000101', 2, '2026-10-10 09:00', 62.0, 115, 75, 13.1, 36.4, 'APTO',   NULL, NULL),  -- 2
('00000000203', '00000000105', 3, '2026-10-20 10:00', 85.0, 125, 82, 15.2, 36.6, 'APTO',   NULL, NULL),  -- 3
('00000000204', '00000000101', 2, '2026-11-02 08:45', 58.0, 110, 70, 12.9, 36.3, 'APTO',   NULL, NULL),  -- 4
('00000000205', '00000000105', 3, '2026-11-05 14:10', 70.0, 118, 78, 14.0, 36.5, 'APTO',   NULL, NULL),  -- 5
('00000000206', '00000000102', 1, '2026-11-10 09:30', 66.0, 122, 80, 13.4, 36.7, 'APTO',   NULL, NULL),  -- 6
('00000000207', '00000000102', 1, '2026-11-12 10:15', 90.0, 130, 85, 15.0, 36.4, 'APTO',   NULL, NULL),  -- 7
('00000000208', '00000000101', 2, '2026-11-16 11:00', 55.0, 108, 70, 12.7, 36.2, 'APTO',   NULL, NULL),  -- 8
('00000000209', '00000000102', 1, '2026-11-03 08:00', 80.0, 120, 80, 14.5, 36.5, 'APTO',   NULL, NULL),  -- 9
('00000000210', '00000000105', 3, '2026-11-18 15:00', 60.0, 112, 74, 13.0, 36.6, 'APTO',   NULL, NULL),  -- 10
('00000000211', '00000000102', 1, '2026-11-19 09:00', 74.0, 128, 84, 14.1, 36.5, 'APTO',   NULL, NULL),  -- 11
('00000000101', '00000000105', 3, '2026-11-20 16:30', 64.0, 116, 76, 13.6, 36.4, 'APTO',   NULL, NULL),  -- 12 (Ana doa em outra unidade)
('00000000212', '00000000101', 2, '2026-11-21 10:00', 57.0, 110, 72, 11.8, 36.5, 'INAPTO',
    'Hemoglobina abaixo do mínimo', 'TEMPORARIA'),                                                          -- 13
('00000000201', '00000000101', 2, '2026-11-22 08:30', 79.0, 121, 79, 14.9, 36.5, 'APTO',   NULL, NULL),  -- 14 (82 dias após a 1ª)
('00000000203', '00000000105', 3, '2026-11-23 09:00', 85.0, 124, 80, 15.0, 36.6, 'INAPTO',
    'Intervalo mínimo entre doações não cumprido', 'TEMPORARIA'),                                           -- 15
('00000000213', '00000000102', 1, '2026-11-04 09:00', 82.0, 124, 80, 15.1, 36.5, 'APTO',   NULL, NULL),  -- 16
('00000000214', '00000000101', 2, '2026-11-06 10:00', 68.0, 114, 74, 13.3, 36.4, 'APTO',   NULL, NULL),  -- 17
('00000000215', '00000000102', 1, '2026-11-09 08:40', 76.0, 126, 82, 14.6, 36.6, 'APTO',   NULL, NULL);  -- 18

-- Doações (numero 1..13). Triagens inaptas (13 e 15) não geram doação.
INSERT INTO doacao (id_triagem, cpf_profissional, data_hora, volume_ml, tipo_coleta) VALUES
( 1, '00000000101', '2026-09-01 08:50', 450, 'SANGUE_TOTAL'),  -- 1  O+  Fernando
( 2, '00000000101', '2026-10-10 09:20', 450, 'SANGUE_TOTAL'),  -- 2  A+  Gabriela
( 3, '00000000105', '2026-10-20 10:20', 450, 'SANGUE_TOTAL'),  -- 3  O-  Henrique
( 4, '00000000101', '2026-11-02 09:05', 420, 'SANGUE_TOTAL'),  -- 4  B+  Isabela
( 5, '00000000105', '2026-11-05 14:30', 450, 'SANGUE_TOTAL'),  -- 5  A-  João
( 6, '00000000102', '2026-11-10 09:50', 450, 'SANGUE_TOTAL'),  -- 6  AB+ Karina
( 7, '00000000102', '2026-11-12 10:35', 450, 'SANGUE_TOTAL'),  -- 7  O+  Lucas
( 8, '00000000101', '2026-11-16 11:20', 420, 'SANGUE_TOTAL'),  -- 8  A+  Mariana
( 9, '00000000102', '2026-11-03 08:20', 450, 'SANGUE_TOTAL'),  -- 9  B-  Nicolas (HCV reagente)
(10, '00000000105', '2026-11-18 15:20', 450, 'SANGUE_TOTAL'),  -- 10 AB- Olívia
(11, '00000000102', '2026-11-19 09:20', 450, 'SANGUE_TOTAL'),  -- 11 O+  Paulo
(12, '00000000105', '2026-11-20 16:50', 450, 'SANGUE_TOTAL'),  -- 12 O-  Ana (em quarentena)
(14, '00000000101', '2026-11-22 08:50', 450, 'SANGUE_TOTAL'),  -- 13 O+  Fernando (em quarentena)
(16, '00000000102', '2026-11-04 09:20', 450, 'SANGUE_TOTAL'),  -- 14 O+  Sérgio
(17, '00000000101', '2026-11-06 10:20', 450, 'SANGUE_TOTAL'),  -- 15 O+  Tatiane
(18, '00000000102', '2026-11-09 09:00', 450, 'SANGUE_TOTAL');  -- 16 A+  Ulisses

-- Exames -----------------------------------------------------------------
INSERT INTO tipo_exame (codigo, nome, metodo) VALUES
('HIV',     'HIV 1 e 2',                       'Sorologia + NAT'),
('HBV',     'Hepatite B (HBsAg e anti-HBc)',   'Sorologia + NAT'),
('HCV',     'Hepatite C',                      'Sorologia + NAT'),
('HTLV',    'HTLV I e II',                     'Sorologia'),
('CHAGAS',  'Doença de Chagas',                'Sorologia'),
('SIFILIS', 'Sífilis',                         'Sorologia');

-- Doações 1–8, 10, 11 e 14–16: todos os exames não reagentes, liberados 2 dias depois.
-- Quem libera: biomédica (unidade 2) ou técnico de laboratório (unidade 1), RI9.
INSERT INTO resultado_exame (numero_doacao, cod_exame, resultado, data_resultado, cpf_profissional)
SELECT d.numero, t.codigo, 'NAO_REAGENTE', d.data_hora::date + 2,
       CASE WHEN d.numero % 2 = 0 THEN '00000000103' ELSE '00000000104' END
FROM doacao d CROSS JOIN tipo_exame t
WHERE d.numero IN (1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 14, 15, 16);

-- Doação 9: HCV reagente → bolsas descartadas e doador bloqueado (RI5).
INSERT INTO resultado_exame (numero_doacao, cod_exame, resultado, data_resultado, cpf_profissional)
SELECT 9, t.codigo,
       CASE WHEN t.codigo = 'HCV' THEN 'REAGENTE' ELSE 'NAO_REAGENTE' END,
       '2026-11-05', '00000000104'
FROM tipo_exame t;

-- Doação 12: só parte dos exames saiu (continua em quarentena). Doação 13: nenhum.
INSERT INTO resultado_exame (numero_doacao, cod_exame, resultado, data_resultado, cpf_profissional) VALUES
(12, 'HIV', 'NAO_REAGENTE', '2026-11-22', '00000000103'),
(12, 'HBV', 'NAO_REAGENTE', '2026-11-22', '00000000103');

-- Bolsas -----------------------------------------------------------------
-- Validade usada (⚠️ conferir na portaria): hemácias 42 dias, plaquetas 5 dias, plasma 365 dias.
-- seq 1 = hemácias, seq 2 = plasma, seq 3 = plaquetas.
INSERT INTO bolsa (numero_doacao, sequencial, componente, volume_ml, data_producao, data_validade,
                   situacao, motivo_descarte, cod_unidade) VALUES
( 1, 1, 'HEMACIAS',  280, '2026-09-01', '2026-10-13', 'VENCIDA',    NULL, 2),
( 1, 2, 'PLASMA',    200, '2026-09-01', '2027-09-01', 'ENVIADA',    NULL, 2),
( 2, 1, 'HEMACIAS',  280, '2026-10-10', '2026-11-21', 'ENVIADA',    NULL, 2),
( 2, 2, 'PLASMA',    200, '2026-10-10', '2027-10-10', 'LIBERADA',   NULL, 2),
( 3, 1, 'HEMACIAS',  280, '2026-10-20', '2026-12-01', 'LIBERADA',   NULL, 1),  -- remanejada da unidade 3 para a 1
( 3, 2, 'PLASMA',    200, '2026-10-20', '2027-10-20', 'LIBERADA',   NULL, 3),
( 4, 1, 'HEMACIAS',  260, '2026-11-02', '2026-12-14', 'ENVIADA',    NULL, 2),
( 4, 2, 'PLASMA',    190, '2026-11-02', '2027-11-02', 'LIBERADA',   NULL, 2),
( 5, 1, 'HEMACIAS',  280, '2026-11-05', '2026-12-17', 'LIBERADA',   NULL, 3),
( 5, 2, 'PLASMA',    200, '2026-11-05', '2027-11-05', 'LIBERADA',   NULL, 3),
( 6, 1, 'HEMACIAS',  280, '2026-11-10', '2026-12-22', 'LIBERADA',   NULL, 1),
( 6, 2, 'PLASMA',    200, '2026-11-10', '2027-11-10', 'LIBERADA',   NULL, 1),
( 6, 3, 'PLAQUETAS',  50, '2026-11-10', '2026-11-15', 'VENCIDA',    NULL, 1),
( 7, 1, 'HEMACIAS',  280, '2026-11-12', '2026-12-24', 'LIBERADA',   NULL, 1),
( 7, 2, 'PLASMA',    200, '2026-11-12', '2027-11-12', 'LIBERADA',   NULL, 1),
( 8, 1, 'HEMACIAS',  260, '2026-11-16', '2026-12-28', 'LIBERADA',   NULL, 2),
( 8, 2, 'PLASMA',    190, '2026-11-16', '2027-11-16', 'LIBERADA',   NULL, 2),
( 9, 1, 'HEMACIAS',  280, '2026-11-03', '2026-12-15', 'DESCARTADA', 'Sorologia reagente (HCV)', 1),
( 9, 2, 'PLASMA',    200, '2026-11-03', '2027-11-03', 'DESCARTADA', 'Sorologia reagente (HCV)', 1),
(10, 1, 'HEMACIAS',  280, '2026-11-18', '2026-12-30', 'LIBERADA',   NULL, 3),
(10, 2, 'PLASMA',    200, '2026-11-18', '2027-11-18', 'LIBERADA',   NULL, 3),
(11, 1, 'HEMACIAS',  280, '2026-11-19', '2026-12-31', 'LIBERADA',   NULL, 1),
(11, 2, 'PLASMA',    200, '2026-11-19', '2027-11-19', 'LIBERADA',   NULL, 1),
(11, 3, 'PLAQUETAS',  50, '2026-11-19', '2026-11-24', 'LIBERADA',   NULL, 1),  -- vence amanhã
(12, 1, 'HEMACIAS',  280, '2026-11-20', '2027-01-01', 'QUARENTENA', NULL, 3),
(12, 2, 'PLASMA',    200, '2026-11-20', '2027-11-20', 'QUARENTENA', NULL, 3),
(13, 1, 'HEMACIAS',  280, '2026-11-22', '2027-01-03', 'QUARENTENA', NULL, 2),
(13, 2, 'PLASMA',    200, '2026-11-22', '2027-11-22', 'QUARENTENA', NULL, 2),
(13, 3, 'PLAQUETAS',  50, '2026-11-22', '2026-11-27', 'QUARENTENA', NULL, 2),
(14, 1, 'HEMACIAS',  280, '2026-11-04', '2026-12-16', 'LIBERADA',   NULL, 1),
(14, 2, 'PLASMA',    200, '2026-11-04', '2027-11-04', 'LIBERADA',   NULL, 1),
(15, 1, 'HEMACIAS',  270, '2026-11-06', '2026-12-18', 'LIBERADA',   NULL, 2),
(15, 2, 'PLASMA',    190, '2026-11-06', '2027-11-06', 'LIBERADA',   NULL, 2),
(16, 1, 'HEMACIAS',  280, '2026-11-09', '2026-12-21', 'LIBERADA',   NULL, 1),
(16, 2, 'PLASMA',    200, '2026-11-09', '2027-11-09', 'LIBERADA',   NULL, 1);

-- Hospitais, solicitações e envios ---------------------------------------
INSERT INTO hospital (cnpj, nome, cidade, telefone) VALUES
('00000000000101', 'Hospital Municipal Norte',   'Joinville',     '4733000101'),
('00000000000102', 'Hospital Santa Clara',       'Florianópolis', '4833000102'),
('00000000000103', 'Hospital Regional do Vale',  'Blumenau',      '4733000103');

INSERT INTO solicitacao (cnpj_hospital, data_hora, urgencia, medico_solicitante, situacao) VALUES
('00000000000101', '2026-10-15 13:00', 'URGENCIA',   'Dr. Tiago Moura (CRM-SC 11111)',   'ATENDIDA'),  -- 1
('00000000000101', '2026-11-05 22:40', 'EMERGENCIA', 'Dra. Vera Antunes (CRM-SC 22222)', 'PARCIAL'),   -- 2
('00000000000103', '2026-11-22 10:00', 'ROTINA',     'Dr. Saulo Reis (CRM-SC 33333)',    'ABERTA');    -- 3

INSERT INTO item_solicitacao (numero_solicitacao, sequencial, componente, grupo_abo, fator_rh, quantidade) VALUES
(1, 1, 'PLASMA',   'O',  '+', 1),
(1, 2, 'HEMACIAS', 'A',  '+', 1),
(2, 1, 'HEMACIAS', 'B',  '+', 2),  -- só 1 enviada até agora → solicitação PARCIAL
(3, 1, 'HEMACIAS', 'O',  '-', 2),
(3, 2, 'PLASMA',   'AB', '+', 1);

-- Bolsas da unidade 2 expedidas pela biomédica lotada lá.
INSERT INTO envio (numero_doacao, sequencial_bolsa, numero_solicitacao, sequencial_item,
                   data_hora_saida, cpf_profissional) VALUES
(1, 2, 1, 1, '2026-10-15 14:00', '00000000103'),
(2, 1, 1, 2, '2026-10-15 14:00', '00000000103'),
(4, 1, 2, 1, '2026-11-05 23:30', '00000000103');

COMMIT;
