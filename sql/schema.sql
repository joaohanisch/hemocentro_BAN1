-- =====================================================================
-- Rede de hemocentros: esquema relacional (PostgreSQL)
-- Projeto final de BAN1 e SOFT, UDESC CCT, 2026/2
-- Gerado a partir do dicionário de dados (ban1-projeto-final-dicionario)
-- Uso: psql -d hemocentro -f sql/schema.sql
-- =====================================================================

DROP TABLE IF EXISTS envio, item_solicitacao, solicitacao, hospital, bolsa,
    resultado_exame, tipo_exame, doacao, triagem, profissional, doador,
    telefone_pessoa, pessoa, unidade CASCADE;

-- ---------------------------------------------------------------------
-- UNIDADE (endereço composto quebrado em rua, numero, cidade, uf)
-- ---------------------------------------------------------------------
CREATE TABLE unidade (
    codigo            SERIAL       PRIMARY KEY,
    nome              VARCHAR(100) NOT NULL,
    tipo              VARCHAR(20)  NOT NULL
                      CHECK (tipo IN ('COORDENADOR', 'REGIONAL', 'POSTO')),
    rua               VARCHAR(100) NOT NULL,
    numero            VARCHAR(10)  NOT NULL,
    cidade            VARCHAR(60)  NOT NULL,
    uf                CHAR(2)      NOT NULL,
    telefone          VARCHAR(15),
    capacidade_diaria INT          NOT NULL CHECK (capacidade_diaria > 0)
);

-- ---------------------------------------------------------------------
-- PESSOA (generalização total e compartilhada → DOADOR, PROFISSIONAL)
-- ---------------------------------------------------------------------
CREATE TABLE pessoa (
    cpf             CHAR(11)     PRIMARY KEY CHECK (cpf ~ '^[0-9]{11}$'),
    nome            VARCHAR(100) NOT NULL,
    data_nascimento DATE         NOT NULL,
    sexo            CHAR(1)      NOT NULL CHECK (sexo IN ('M', 'F'))
);

-- Atributo multivalorado {telefone}
CREATE TABLE telefone_pessoa (
    cpf      CHAR(11)    REFERENCES pessoa (cpf) ON DELETE CASCADE,
    telefone VARCHAR(15),
    PRIMARY KEY (cpf, telefone)
);

CREATE TABLE doador (
    cpf             CHAR(11)    PRIMARY KEY REFERENCES pessoa (cpf) ON DELETE CASCADE,
    grupo_abo       VARCHAR(2)  NOT NULL CHECK (grupo_abo IN ('A', 'B', 'AB', 'O')),
    fator_rh        CHAR(1)     NOT NULL CHECK (fator_rh IN ('+', '-')),
    bloqueado       BOOLEAN     NOT NULL DEFAULT FALSE,
    motivo_bloqueio VARCHAR(200),
    CHECK (bloqueado = (motivo_bloqueio IS NOT NULL))
);

CREATE TABLE profissional (
    cpf               CHAR(11)    PRIMARY KEY REFERENCES pessoa (cpf) ON DELETE CASCADE,
    registro_conselho VARCHAR(20) NOT NULL UNIQUE,
    funcao            VARCHAR(20) NOT NULL
                      CHECK (funcao IN ('ENFERMEIRO', 'MEDICO', 'TEC_LAB', 'BIOMEDICO')),
    cod_unidade       INT         NOT NULL REFERENCES unidade (codigo)      -- LOTADO_EM
);

-- ---------------------------------------------------------------------
-- TRIAGEM e DOACAO (GERA é 1:1 → FK UNIQUE em doacao)
-- ---------------------------------------------------------------------
CREATE TABLE triagem (
    id                 SERIAL       PRIMARY KEY,
    cpf_doador         CHAR(11)     NOT NULL REFERENCES doador (cpf),        -- PASSA_POR
    cpf_profissional   CHAR(11)     NOT NULL REFERENCES profissional (cpf),  -- TRIA
    cod_unidade        INT          NOT NULL REFERENCES unidade (codigo),    -- OCORRE_EM
    data_hora          TIMESTAMP    NOT NULL,
    peso               NUMERIC(5,2) NOT NULL CHECK (peso > 0),
    pressao_sistolica  SMALLINT     NOT NULL,
    pressao_diastolica SMALLINT     NOT NULL,
    hemoglobina        NUMERIC(4,1) NOT NULL,
    temperatura        NUMERIC(3,1) NOT NULL,
    resultado          VARCHAR(6)   NOT NULL CHECK (resultado IN ('APTO', 'INAPTO')),
    motivo_inaptidao   VARCHAR(200),
    tipo_inaptidao     VARCHAR(10)  CHECK (tipo_inaptidao IN ('TEMPORARIA', 'DEFINITIVA')),
    -- RI10: motivo e tipo de inaptidão só existem quando o resultado é INAPTO
    CHECK ((resultado = 'INAPTO') = (motivo_inaptidao IS NOT NULL)),
    CHECK ((resultado = 'INAPTO') = (tipo_inaptidao IS NOT NULL))
);

CREATE TABLE doacao (
    numero           SERIAL      PRIMARY KEY,
    id_triagem       INT         NOT NULL UNIQUE REFERENCES triagem (id),    -- GERA
    cpf_profissional CHAR(11)    NOT NULL REFERENCES profissional (cpf),     -- PUNCIONA
    data_hora        TIMESTAMP   NOT NULL,
    volume_ml        SMALLINT    NOT NULL CHECK (volume_ml BETWEEN 300 AND 500),
    tipo_coleta      VARCHAR(12) NOT NULL CHECK (tipo_coleta IN ('SANGUE_TOTAL', 'AFERESE'))
);

-- ---------------------------------------------------------------------
-- Exames: RESULTADO_EXAME é a entidade associativa DOACAO x TIPO_EXAME
-- ---------------------------------------------------------------------
CREATE TABLE tipo_exame (
    codigo VARCHAR(10) PRIMARY KEY,
    nome   VARCHAR(60) NOT NULL,
    metodo VARCHAR(60) NOT NULL
);

CREATE TABLE resultado_exame (
    numero_doacao    INT         REFERENCES doacao (numero) ON DELETE CASCADE,
    cod_exame        VARCHAR(10) REFERENCES tipo_exame (codigo),
    resultado        VARCHAR(14) NOT NULL
                     CHECK (resultado IN ('REAGENTE', 'NAO_REAGENTE', 'INCONCLUSIVO')),
    data_resultado   DATE        NOT NULL,
    cpf_profissional CHAR(11)    NOT NULL REFERENCES profissional (cpf),     -- LIBERADO_POR
    PRIMARY KEY (numero_doacao, cod_exame)
);

-- ---------------------------------------------------------------------
-- BOLSA: entidade fraca de DOACAO (FRACIONA)
-- ---------------------------------------------------------------------
CREATE TABLE bolsa (
    numero_doacao   INT          REFERENCES doacao (numero) ON DELETE CASCADE,
    sequencial      SMALLINT     CHECK (sequencial > 0),
    componente      VARCHAR(10)  NOT NULL
                    CHECK (componente IN ('HEMACIAS', 'PLAQUETAS', 'PLASMA')),
    volume_ml       SMALLINT     NOT NULL CHECK (volume_ml > 0),
    data_producao   DATE         NOT NULL,
    data_validade   DATE         NOT NULL,
    situacao        VARCHAR(12)  NOT NULL DEFAULT 'QUARENTENA'
                    CHECK (situacao IN ('QUARENTENA', 'LIBERADA', 'DESCARTADA', 'ENVIADA', 'VENCIDA')),
    motivo_descarte VARCHAR(200),
    cod_unidade     INT          NOT NULL REFERENCES unidade (codigo),       -- ARMAZENADA_EM
    PRIMARY KEY (numero_doacao, sequencial),
    CHECK (data_validade > data_producao),                                   -- RI6 (parte)
    CHECK ((situacao = 'DESCARTADA') = (motivo_descarte IS NOT NULL))        -- RI11
);

-- ---------------------------------------------------------------------
-- Distribuição: HOSPITAL, SOLICITACAO, ITEM_SOLICITACAO (fraca), ENVIO (associativa)
-- ---------------------------------------------------------------------
CREATE TABLE hospital (
    cnpj     CHAR(14)     PRIMARY KEY CHECK (cnpj ~ '^[0-9]{14}$'),
    nome     VARCHAR(100) NOT NULL,
    cidade   VARCHAR(60)  NOT NULL,
    telefone VARCHAR(15)
);

CREATE TABLE solicitacao (
    numero             SERIAL       PRIMARY KEY,
    cnpj_hospital      CHAR(14)     NOT NULL REFERENCES hospital (cnpj),     -- FAZ
    data_hora          TIMESTAMP    NOT NULL,
    urgencia           VARCHAR(10)  NOT NULL
                       CHECK (urgencia IN ('ROTINA', 'URGENCIA', 'EMERGENCIA')),
    medico_solicitante VARCHAR(100) NOT NULL,
    situacao           VARCHAR(10)  NOT NULL DEFAULT 'ABERTA'
                       CHECK (situacao IN ('ABERTA', 'PARCIAL', 'ATENDIDA', 'CANCELADA'))
);

CREATE TABLE item_solicitacao (
    numero_solicitacao INT         REFERENCES solicitacao (numero) ON DELETE CASCADE,  -- CONTEM
    sequencial         SMALLINT    CHECK (sequencial > 0),
    componente         VARCHAR(10) NOT NULL
                       CHECK (componente IN ('HEMACIAS', 'PLAQUETAS', 'PLASMA')),
    grupo_abo          VARCHAR(2)  NOT NULL CHECK (grupo_abo IN ('A', 'B', 'AB', 'O')),
    fator_rh           CHAR(1)     NOT NULL CHECK (fator_rh IN ('+', '-')),
    quantidade         SMALLINT    NOT NULL CHECK (quantidade > 0),
    PRIMARY KEY (numero_solicitacao, sequencial)
);

-- PK = PK da bolsa: uma bolsa é enviada no máximo uma vez
CREATE TABLE envio (
    numero_doacao      INT       NOT NULL,
    sequencial_bolsa   SMALLINT  NOT NULL,
    numero_solicitacao INT       NOT NULL,
    sequencial_item    SMALLINT  NOT NULL,
    data_hora_saida    TIMESTAMP NOT NULL,
    cpf_profissional   CHAR(11)  NOT NULL REFERENCES profissional (cpf),     -- EXPEDIDO_POR
    PRIMARY KEY (numero_doacao, sequencial_bolsa),
    FOREIGN KEY (numero_doacao, sequencial_bolsa)
        REFERENCES bolsa (numero_doacao, sequencial),
    FOREIGN KEY (numero_solicitacao, sequencial_item)
        REFERENCES item_solicitacao (numero_solicitacao, sequencial)
);
