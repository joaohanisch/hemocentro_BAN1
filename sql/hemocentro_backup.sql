--
-- PostgreSQL database dump
--


-- Dumped from database version 16.16 (Homebrew)
-- Dumped by pg_dump version 16.16 (Homebrew)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: bolsa; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.bolsa (
    numero_doacao integer NOT NULL,
    sequencial smallint NOT NULL,
    componente character varying(10) NOT NULL,
    volume_ml smallint NOT NULL,
    data_producao date NOT NULL,
    data_validade date NOT NULL,
    situacao character varying(12) DEFAULT 'QUARENTENA'::character varying NOT NULL,
    motivo_descarte character varying(200),
    cod_unidade integer NOT NULL,
    CONSTRAINT bolsa_check CHECK ((data_validade > data_producao)),
    CONSTRAINT bolsa_check1 CHECK ((((situacao)::text = 'DESCARTADA'::text) = (motivo_descarte IS NOT NULL))),
    CONSTRAINT bolsa_componente_check CHECK (((componente)::text = ANY ((ARRAY['HEMACIAS'::character varying, 'PLAQUETAS'::character varying, 'PLASMA'::character varying])::text[]))),
    CONSTRAINT bolsa_sequencial_check CHECK ((sequencial > 0)),
    CONSTRAINT bolsa_situacao_check CHECK (((situacao)::text = ANY ((ARRAY['QUARENTENA'::character varying, 'LIBERADA'::character varying, 'DESCARTADA'::character varying, 'ENVIADA'::character varying, 'VENCIDA'::character varying])::text[]))),
    CONSTRAINT bolsa_volume_ml_check CHECK ((volume_ml > 0))
);


--
-- Name: doacao; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.doacao (
    numero integer NOT NULL,
    id_triagem integer NOT NULL,
    cpf_profissional character(11) NOT NULL,
    data_hora timestamp without time zone NOT NULL,
    volume_ml smallint NOT NULL,
    tipo_coleta character varying(12) NOT NULL,
    CONSTRAINT doacao_tipo_coleta_check CHECK (((tipo_coleta)::text = ANY ((ARRAY['SANGUE_TOTAL'::character varying, 'AFERESE'::character varying])::text[]))),
    CONSTRAINT doacao_volume_ml_check CHECK (((volume_ml >= 300) AND (volume_ml <= 500)))
);


--
-- Name: doacao_numero_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.doacao_numero_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: doacao_numero_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.doacao_numero_seq OWNED BY public.doacao.numero;


--
-- Name: doador; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.doador (
    cpf character(11) NOT NULL,
    grupo_abo character varying(2) NOT NULL,
    fator_rh character(1) NOT NULL,
    bloqueado boolean DEFAULT false NOT NULL,
    motivo_bloqueio character varying(200),
    CONSTRAINT doador_check CHECK ((bloqueado = (motivo_bloqueio IS NOT NULL))),
    CONSTRAINT doador_fator_rh_check CHECK ((fator_rh = ANY (ARRAY['+'::bpchar, '-'::bpchar]))),
    CONSTRAINT doador_grupo_abo_check CHECK (((grupo_abo)::text = ANY ((ARRAY['A'::character varying, 'B'::character varying, 'AB'::character varying, 'O'::character varying])::text[])))
);


--
-- Name: envio; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.envio (
    numero_doacao integer NOT NULL,
    sequencial_bolsa smallint NOT NULL,
    numero_solicitacao integer NOT NULL,
    sequencial_item smallint NOT NULL,
    data_hora_saida timestamp without time zone NOT NULL,
    cpf_profissional character(11) NOT NULL
);


--
-- Name: hospital; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hospital (
    cnpj character(14) NOT NULL,
    nome character varying(100) NOT NULL,
    cidade character varying(60) NOT NULL,
    telefone character varying(15),
    CONSTRAINT hospital_cnpj_check CHECK ((cnpj ~ '^[0-9]{14}$'::text))
);


--
-- Name: item_solicitacao; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.item_solicitacao (
    numero_solicitacao integer NOT NULL,
    sequencial smallint NOT NULL,
    componente character varying(10) NOT NULL,
    grupo_abo character varying(2) NOT NULL,
    fator_rh character(1) NOT NULL,
    quantidade smallint NOT NULL,
    CONSTRAINT item_solicitacao_componente_check CHECK (((componente)::text = ANY ((ARRAY['HEMACIAS'::character varying, 'PLAQUETAS'::character varying, 'PLASMA'::character varying])::text[]))),
    CONSTRAINT item_solicitacao_fator_rh_check CHECK ((fator_rh = ANY (ARRAY['+'::bpchar, '-'::bpchar]))),
    CONSTRAINT item_solicitacao_grupo_abo_check CHECK (((grupo_abo)::text = ANY ((ARRAY['A'::character varying, 'B'::character varying, 'AB'::character varying, 'O'::character varying])::text[]))),
    CONSTRAINT item_solicitacao_quantidade_check CHECK ((quantidade > 0)),
    CONSTRAINT item_solicitacao_sequencial_check CHECK ((sequencial > 0))
);


--
-- Name: pessoa; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pessoa (
    cpf character(11) NOT NULL,
    nome character varying(100) NOT NULL,
    data_nascimento date NOT NULL,
    sexo character(1) NOT NULL,
    CONSTRAINT pessoa_cpf_check CHECK ((cpf ~ '^[0-9]{11}$'::text)),
    CONSTRAINT pessoa_sexo_check CHECK ((sexo = ANY (ARRAY['M'::bpchar, 'F'::bpchar])))
);


--
-- Name: profissional; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.profissional (
    cpf character(11) NOT NULL,
    registro_conselho character varying(20) NOT NULL,
    funcao character varying(20) NOT NULL,
    cod_unidade integer NOT NULL,
    CONSTRAINT profissional_funcao_check CHECK (((funcao)::text = ANY ((ARRAY['ENFERMEIRO'::character varying, 'MEDICO'::character varying, 'TEC_LAB'::character varying, 'BIOMEDICO'::character varying])::text[])))
);


--
-- Name: resultado_exame; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.resultado_exame (
    numero_doacao integer NOT NULL,
    cod_exame character varying(10) NOT NULL,
    resultado character varying(14) NOT NULL,
    data_resultado date NOT NULL,
    cpf_profissional character(11) NOT NULL,
    CONSTRAINT resultado_exame_resultado_check CHECK (((resultado)::text = ANY ((ARRAY['REAGENTE'::character varying, 'NAO_REAGENTE'::character varying, 'INCONCLUSIVO'::character varying])::text[])))
);


--
-- Name: solicitacao; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.solicitacao (
    numero integer NOT NULL,
    cnpj_hospital character(14) NOT NULL,
    data_hora timestamp without time zone NOT NULL,
    urgencia character varying(10) NOT NULL,
    medico_solicitante character varying(100) NOT NULL,
    situacao character varying(10) DEFAULT 'ABERTA'::character varying NOT NULL,
    CONSTRAINT solicitacao_situacao_check CHECK (((situacao)::text = ANY ((ARRAY['ABERTA'::character varying, 'PARCIAL'::character varying, 'ATENDIDA'::character varying, 'CANCELADA'::character varying])::text[]))),
    CONSTRAINT solicitacao_urgencia_check CHECK (((urgencia)::text = ANY ((ARRAY['ROTINA'::character varying, 'URGENCIA'::character varying, 'EMERGENCIA'::character varying])::text[])))
);


--
-- Name: solicitacao_numero_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.solicitacao_numero_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: solicitacao_numero_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.solicitacao_numero_seq OWNED BY public.solicitacao.numero;


--
-- Name: telefone_pessoa; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.telefone_pessoa (
    cpf character(11) NOT NULL,
    telefone character varying(15) NOT NULL
);


--
-- Name: tipo_exame; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tipo_exame (
    codigo character varying(10) NOT NULL,
    nome character varying(60) NOT NULL,
    metodo character varying(60) NOT NULL
);


--
-- Name: triagem; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.triagem (
    id integer NOT NULL,
    cpf_doador character(11) NOT NULL,
    cpf_profissional character(11) NOT NULL,
    cod_unidade integer NOT NULL,
    data_hora timestamp without time zone NOT NULL,
    peso numeric(5,2) NOT NULL,
    pressao_sistolica smallint NOT NULL,
    pressao_diastolica smallint NOT NULL,
    hemoglobina numeric(4,1) NOT NULL,
    temperatura numeric(3,1) NOT NULL,
    resultado character varying(6) NOT NULL,
    motivo_inaptidao character varying(200),
    tipo_inaptidao character varying(10),
    CONSTRAINT triagem_check CHECK ((((resultado)::text = 'INAPTO'::text) = (motivo_inaptidao IS NOT NULL))),
    CONSTRAINT triagem_check1 CHECK ((((resultado)::text = 'INAPTO'::text) = (tipo_inaptidao IS NOT NULL))),
    CONSTRAINT triagem_peso_check CHECK ((peso > (0)::numeric)),
    CONSTRAINT triagem_resultado_check CHECK (((resultado)::text = ANY ((ARRAY['APTO'::character varying, 'INAPTO'::character varying])::text[]))),
    CONSTRAINT triagem_tipo_inaptidao_check CHECK (((tipo_inaptidao)::text = ANY ((ARRAY['TEMPORARIA'::character varying, 'DEFINITIVA'::character varying])::text[])))
);


--
-- Name: triagem_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.triagem_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: triagem_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.triagem_id_seq OWNED BY public.triagem.id;


--
-- Name: unidade; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.unidade (
    codigo integer NOT NULL,
    nome character varying(100) NOT NULL,
    tipo character varying(20) NOT NULL,
    rua character varying(100) NOT NULL,
    numero character varying(10) NOT NULL,
    cidade character varying(60) NOT NULL,
    uf character(2) NOT NULL,
    telefone character varying(15),
    capacidade_diaria integer NOT NULL,
    CONSTRAINT unidade_capacidade_diaria_check CHECK ((capacidade_diaria > 0)),
    CONSTRAINT unidade_tipo_check CHECK (((tipo)::text = ANY ((ARRAY['COORDENADOR'::character varying, 'REGIONAL'::character varying, 'POSTO'::character varying])::text[])))
);


--
-- Name: unidade_codigo_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.unidade_codigo_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: unidade_codigo_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.unidade_codigo_seq OWNED BY public.unidade.codigo;


--
-- Name: doacao numero; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.doacao ALTER COLUMN numero SET DEFAULT nextval('public.doacao_numero_seq'::regclass);


--
-- Name: solicitacao numero; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.solicitacao ALTER COLUMN numero SET DEFAULT nextval('public.solicitacao_numero_seq'::regclass);


--
-- Name: triagem id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.triagem ALTER COLUMN id SET DEFAULT nextval('public.triagem_id_seq'::regclass);


--
-- Name: unidade codigo; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.unidade ALTER COLUMN codigo SET DEFAULT nextval('public.unidade_codigo_seq'::regclass);


--
-- Data for Name: bolsa; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.bolsa VALUES (1, 1, 'HEMACIAS', 280, '2026-09-01', '2026-10-13', 'VENCIDA', NULL, 2);
INSERT INTO public.bolsa VALUES (1, 2, 'PLASMA', 200, '2026-09-01', '2027-09-01', 'ENVIADA', NULL, 2);
INSERT INTO public.bolsa VALUES (2, 1, 'HEMACIAS', 280, '2026-10-10', '2026-11-21', 'ENVIADA', NULL, 2);
INSERT INTO public.bolsa VALUES (2, 2, 'PLASMA', 200, '2026-10-10', '2027-10-10', 'LIBERADA', NULL, 2);
INSERT INTO public.bolsa VALUES (3, 1, 'HEMACIAS', 280, '2026-10-20', '2026-12-01', 'LIBERADA', NULL, 1);
INSERT INTO public.bolsa VALUES (3, 2, 'PLASMA', 200, '2026-10-20', '2027-10-20', 'LIBERADA', NULL, 3);
INSERT INTO public.bolsa VALUES (4, 1, 'HEMACIAS', 260, '2026-11-02', '2026-12-14', 'ENVIADA', NULL, 2);
INSERT INTO public.bolsa VALUES (4, 2, 'PLASMA', 190, '2026-11-02', '2027-11-02', 'LIBERADA', NULL, 2);
INSERT INTO public.bolsa VALUES (5, 1, 'HEMACIAS', 280, '2026-11-05', '2026-12-17', 'LIBERADA', NULL, 3);
INSERT INTO public.bolsa VALUES (5, 2, 'PLASMA', 200, '2026-11-05', '2027-11-05', 'LIBERADA', NULL, 3);
INSERT INTO public.bolsa VALUES (6, 1, 'HEMACIAS', 280, '2026-11-10', '2026-12-22', 'LIBERADA', NULL, 1);
INSERT INTO public.bolsa VALUES (6, 2, 'PLASMA', 200, '2026-11-10', '2027-11-10', 'LIBERADA', NULL, 1);
INSERT INTO public.bolsa VALUES (6, 3, 'PLAQUETAS', 50, '2026-11-10', '2026-11-15', 'VENCIDA', NULL, 1);
INSERT INTO public.bolsa VALUES (7, 1, 'HEMACIAS', 280, '2026-11-12', '2026-12-24', 'LIBERADA', NULL, 1);
INSERT INTO public.bolsa VALUES (7, 2, 'PLASMA', 200, '2026-11-12', '2027-11-12', 'LIBERADA', NULL, 1);
INSERT INTO public.bolsa VALUES (8, 1, 'HEMACIAS', 260, '2026-11-16', '2026-12-28', 'LIBERADA', NULL, 2);
INSERT INTO public.bolsa VALUES (8, 2, 'PLASMA', 190, '2026-11-16', '2027-11-16', 'LIBERADA', NULL, 2);
INSERT INTO public.bolsa VALUES (9, 1, 'HEMACIAS', 280, '2026-11-03', '2026-12-15', 'DESCARTADA', 'Sorologia reagente (HCV)', 1);
INSERT INTO public.bolsa VALUES (9, 2, 'PLASMA', 200, '2026-11-03', '2027-11-03', 'DESCARTADA', 'Sorologia reagente (HCV)', 1);
INSERT INTO public.bolsa VALUES (10, 1, 'HEMACIAS', 280, '2026-11-18', '2026-12-30', 'LIBERADA', NULL, 3);
INSERT INTO public.bolsa VALUES (10, 2, 'PLASMA', 200, '2026-11-18', '2027-11-18', 'LIBERADA', NULL, 3);
INSERT INTO public.bolsa VALUES (11, 1, 'HEMACIAS', 280, '2026-11-19', '2026-12-31', 'LIBERADA', NULL, 1);
INSERT INTO public.bolsa VALUES (11, 2, 'PLASMA', 200, '2026-11-19', '2027-11-19', 'LIBERADA', NULL, 1);
INSERT INTO public.bolsa VALUES (11, 3, 'PLAQUETAS', 50, '2026-11-19', '2026-11-24', 'LIBERADA', NULL, 1);
INSERT INTO public.bolsa VALUES (12, 1, 'HEMACIAS', 280, '2026-11-20', '2027-01-01', 'QUARENTENA', NULL, 3);
INSERT INTO public.bolsa VALUES (12, 2, 'PLASMA', 200, '2026-11-20', '2027-11-20', 'QUARENTENA', NULL, 3);
INSERT INTO public.bolsa VALUES (13, 1, 'HEMACIAS', 280, '2026-11-22', '2027-01-03', 'QUARENTENA', NULL, 2);
INSERT INTO public.bolsa VALUES (13, 2, 'PLASMA', 200, '2026-11-22', '2027-11-22', 'QUARENTENA', NULL, 2);
INSERT INTO public.bolsa VALUES (13, 3, 'PLAQUETAS', 50, '2026-11-22', '2026-11-27', 'QUARENTENA', NULL, 2);
INSERT INTO public.bolsa VALUES (14, 1, 'HEMACIAS', 280, '2026-11-04', '2026-12-16', 'LIBERADA', NULL, 1);
INSERT INTO public.bolsa VALUES (14, 2, 'PLASMA', 200, '2026-11-04', '2027-11-04', 'LIBERADA', NULL, 1);
INSERT INTO public.bolsa VALUES (15, 1, 'HEMACIAS', 270, '2026-11-06', '2026-12-18', 'LIBERADA', NULL, 2);
INSERT INTO public.bolsa VALUES (15, 2, 'PLASMA', 190, '2026-11-06', '2027-11-06', 'LIBERADA', NULL, 2);
INSERT INTO public.bolsa VALUES (16, 1, 'HEMACIAS', 280, '2026-11-09', '2026-12-21', 'LIBERADA', NULL, 1);
INSERT INTO public.bolsa VALUES (16, 2, 'PLASMA', 200, '2026-11-09', '2027-11-09', 'LIBERADA', NULL, 1);


--
-- Data for Name: doacao; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.doacao VALUES (1, 1, '00000000101', '2026-09-01 08:50:00', 450, 'SANGUE_TOTAL');
INSERT INTO public.doacao VALUES (2, 2, '00000000101', '2026-10-10 09:20:00', 450, 'SANGUE_TOTAL');
INSERT INTO public.doacao VALUES (3, 3, '00000000105', '2026-10-20 10:20:00', 450, 'SANGUE_TOTAL');
INSERT INTO public.doacao VALUES (4, 4, '00000000101', '2026-11-02 09:05:00', 420, 'SANGUE_TOTAL');
INSERT INTO public.doacao VALUES (5, 5, '00000000105', '2026-11-05 14:30:00', 450, 'SANGUE_TOTAL');
INSERT INTO public.doacao VALUES (6, 6, '00000000102', '2026-11-10 09:50:00', 450, 'SANGUE_TOTAL');
INSERT INTO public.doacao VALUES (7, 7, '00000000102', '2026-11-12 10:35:00', 450, 'SANGUE_TOTAL');
INSERT INTO public.doacao VALUES (8, 8, '00000000101', '2026-11-16 11:20:00', 420, 'SANGUE_TOTAL');
INSERT INTO public.doacao VALUES (9, 9, '00000000102', '2026-11-03 08:20:00', 450, 'SANGUE_TOTAL');
INSERT INTO public.doacao VALUES (10, 10, '00000000105', '2026-11-18 15:20:00', 450, 'SANGUE_TOTAL');
INSERT INTO public.doacao VALUES (11, 11, '00000000102', '2026-11-19 09:20:00', 450, 'SANGUE_TOTAL');
INSERT INTO public.doacao VALUES (12, 12, '00000000105', '2026-11-20 16:50:00', 450, 'SANGUE_TOTAL');
INSERT INTO public.doacao VALUES (13, 14, '00000000101', '2026-11-22 08:50:00', 450, 'SANGUE_TOTAL');
INSERT INTO public.doacao VALUES (14, 16, '00000000102', '2026-11-04 09:20:00', 450, 'SANGUE_TOTAL');
INSERT INTO public.doacao VALUES (15, 17, '00000000101', '2026-11-06 10:20:00', 450, 'SANGUE_TOTAL');
INSERT INTO public.doacao VALUES (16, 18, '00000000102', '2026-11-09 09:00:00', 450, 'SANGUE_TOTAL');


--
-- Data for Name: doador; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.doador VALUES ('00000000101', 'O', '-', false, NULL);
INSERT INTO public.doador VALUES ('00000000201', 'O', '+', false, NULL);
INSERT INTO public.doador VALUES ('00000000202', 'A', '+', false, NULL);
INSERT INTO public.doador VALUES ('00000000203', 'O', '-', false, NULL);
INSERT INTO public.doador VALUES ('00000000204', 'B', '+', false, NULL);
INSERT INTO public.doador VALUES ('00000000205', 'A', '-', false, NULL);
INSERT INTO public.doador VALUES ('00000000206', 'AB', '+', false, NULL);
INSERT INTO public.doador VALUES ('00000000207', 'O', '+', false, NULL);
INSERT INTO public.doador VALUES ('00000000208', 'A', '+', false, NULL);
INSERT INTO public.doador VALUES ('00000000209', 'B', '-', true, 'Sorologia reagente para hepatite C na doação 9');
INSERT INTO public.doador VALUES ('00000000210', 'AB', '-', false, NULL);
INSERT INTO public.doador VALUES ('00000000211', 'O', '+', false, NULL);
INSERT INTO public.doador VALUES ('00000000212', 'A', '+', false, NULL);
INSERT INTO public.doador VALUES ('00000000213', 'O', '+', false, NULL);
INSERT INTO public.doador VALUES ('00000000214', 'O', '+', false, NULL);
INSERT INTO public.doador VALUES ('00000000215', 'A', '+', false, NULL);
INSERT INTO public.doador VALUES ('00000000216', 'B', '+', false, NULL);


--
-- Data for Name: envio; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.envio VALUES (1, 2, 1, 1, '2026-10-15 14:00:00', '00000000103');
INSERT INTO public.envio VALUES (2, 1, 1, 2, '2026-10-15 14:00:00', '00000000103');
INSERT INTO public.envio VALUES (4, 1, 2, 1, '2026-11-05 23:30:00', '00000000103');


--
-- Data for Name: hospital; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.hospital VALUES ('00000000000101', 'Hospital Municipal Norte', 'Joinville', '4733000101');
INSERT INTO public.hospital VALUES ('00000000000102', 'Hospital Santa Clara', 'Florianópolis', '4833000102');
INSERT INTO public.hospital VALUES ('00000000000103', 'Hospital Regional do Vale', 'Blumenau', '4733000103');


--
-- Data for Name: item_solicitacao; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.item_solicitacao VALUES (1, 1, 'PLASMA', 'O', '+', 1);
INSERT INTO public.item_solicitacao VALUES (1, 2, 'HEMACIAS', 'A', '+', 1);
INSERT INTO public.item_solicitacao VALUES (2, 1, 'HEMACIAS', 'B', '+', 2);
INSERT INTO public.item_solicitacao VALUES (3, 1, 'HEMACIAS', 'O', '-', 2);
INSERT INTO public.item_solicitacao VALUES (3, 2, 'PLASMA', 'AB', '+', 1);


--
-- Data for Name: pessoa; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.pessoa VALUES ('00000000101', 'Ana Souza', '1985-03-10', 'F');
INSERT INTO public.pessoa VALUES ('00000000102', 'Bruno Lima', '1979-07-22', 'M');
INSERT INTO public.pessoa VALUES ('00000000103', 'Carla Mendes', '1990-11-05', 'F');
INSERT INTO public.pessoa VALUES ('00000000104', 'Diego Ramos', '1988-01-30', 'M');
INSERT INTO public.pessoa VALUES ('00000000105', 'Elisa Prado', '1992-06-14', 'F');
INSERT INTO public.pessoa VALUES ('00000000201', 'Fernando Alves', '1995-02-11', 'M');
INSERT INTO public.pessoa VALUES ('00000000202', 'Gabriela Costa', '2000-08-19', 'F');
INSERT INTO public.pessoa VALUES ('00000000203', 'Henrique Dias', '1987-12-03', 'M');
INSERT INTO public.pessoa VALUES ('00000000204', 'Isabela Rocha', '1998-04-27', 'F');
INSERT INTO public.pessoa VALUES ('00000000205', 'João Nunes', '2003-09-09', 'M');
INSERT INTO public.pessoa VALUES ('00000000206', 'Karina Teixeira', '1975-01-15', 'F');
INSERT INTO public.pessoa VALUES ('00000000207', 'Lucas Martins', '1969-10-30', 'M');
INSERT INTO public.pessoa VALUES ('00000000208', 'Mariana Lopes', '2008-05-20', 'F');
INSERT INTO public.pessoa VALUES ('00000000209', 'Nicolas Freitas', '1990-03-03', 'M');
INSERT INTO public.pessoa VALUES ('00000000210', 'Olívia Barros', '1983-07-07', 'F');
INSERT INTO public.pessoa VALUES ('00000000211', 'Paulo Cardoso', '1958-12-12', 'M');
INSERT INTO public.pessoa VALUES ('00000000212', 'Renata Pires', '2001-11-11', 'F');
INSERT INTO public.pessoa VALUES ('00000000213', 'Sérgio Vieira', '1993-04-04', 'M');
INSERT INTO public.pessoa VALUES ('00000000214', 'Tatiane Melo', '1996-08-08', 'F');
INSERT INTO public.pessoa VALUES ('00000000215', 'Ulisses Brandão', '1985-02-02', 'M');
INSERT INTO public.pessoa VALUES ('00000000216', 'Vítor Campos', '1999-09-19', 'M');


--
-- Data for Name: profissional; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.profissional VALUES ('00000000101', 'COREN-SC 123456', 'ENFERMEIRO', 2);
INSERT INTO public.profissional VALUES ('00000000102', 'CRM-SC 54321', 'MEDICO', 1);
INSERT INTO public.profissional VALUES ('00000000103', 'CRBM-5 7788', 'BIOMEDICO', 2);
INSERT INTO public.profissional VALUES ('00000000104', 'CRT-SC 4410', 'TEC_LAB', 1);
INSERT INTO public.profissional VALUES ('00000000105', 'COREN-SC 223344', 'ENFERMEIRO', 3);


--
-- Data for Name: resultado_exame; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.resultado_exame VALUES (1, 'HIV', 'NAO_REAGENTE', '2026-09-03', '00000000104');
INSERT INTO public.resultado_exame VALUES (2, 'HIV', 'NAO_REAGENTE', '2026-10-12', '00000000103');
INSERT INTO public.resultado_exame VALUES (3, 'HIV', 'NAO_REAGENTE', '2026-10-22', '00000000104');
INSERT INTO public.resultado_exame VALUES (4, 'HIV', 'NAO_REAGENTE', '2026-11-04', '00000000103');
INSERT INTO public.resultado_exame VALUES (5, 'HIV', 'NAO_REAGENTE', '2026-11-07', '00000000104');
INSERT INTO public.resultado_exame VALUES (6, 'HIV', 'NAO_REAGENTE', '2026-11-12', '00000000103');
INSERT INTO public.resultado_exame VALUES (7, 'HIV', 'NAO_REAGENTE', '2026-11-14', '00000000104');
INSERT INTO public.resultado_exame VALUES (8, 'HIV', 'NAO_REAGENTE', '2026-11-18', '00000000103');
INSERT INTO public.resultado_exame VALUES (10, 'HIV', 'NAO_REAGENTE', '2026-11-20', '00000000103');
INSERT INTO public.resultado_exame VALUES (11, 'HIV', 'NAO_REAGENTE', '2026-11-21', '00000000104');
INSERT INTO public.resultado_exame VALUES (14, 'HIV', 'NAO_REAGENTE', '2026-11-06', '00000000103');
INSERT INTO public.resultado_exame VALUES (15, 'HIV', 'NAO_REAGENTE', '2026-11-08', '00000000104');
INSERT INTO public.resultado_exame VALUES (16, 'HIV', 'NAO_REAGENTE', '2026-11-11', '00000000103');
INSERT INTO public.resultado_exame VALUES (1, 'HBV', 'NAO_REAGENTE', '2026-09-03', '00000000104');
INSERT INTO public.resultado_exame VALUES (2, 'HBV', 'NAO_REAGENTE', '2026-10-12', '00000000103');
INSERT INTO public.resultado_exame VALUES (3, 'HBV', 'NAO_REAGENTE', '2026-10-22', '00000000104');
INSERT INTO public.resultado_exame VALUES (4, 'HBV', 'NAO_REAGENTE', '2026-11-04', '00000000103');
INSERT INTO public.resultado_exame VALUES (5, 'HBV', 'NAO_REAGENTE', '2026-11-07', '00000000104');
INSERT INTO public.resultado_exame VALUES (6, 'HBV', 'NAO_REAGENTE', '2026-11-12', '00000000103');
INSERT INTO public.resultado_exame VALUES (7, 'HBV', 'NAO_REAGENTE', '2026-11-14', '00000000104');
INSERT INTO public.resultado_exame VALUES (8, 'HBV', 'NAO_REAGENTE', '2026-11-18', '00000000103');
INSERT INTO public.resultado_exame VALUES (10, 'HBV', 'NAO_REAGENTE', '2026-11-20', '00000000103');
INSERT INTO public.resultado_exame VALUES (11, 'HBV', 'NAO_REAGENTE', '2026-11-21', '00000000104');
INSERT INTO public.resultado_exame VALUES (14, 'HBV', 'NAO_REAGENTE', '2026-11-06', '00000000103');
INSERT INTO public.resultado_exame VALUES (15, 'HBV', 'NAO_REAGENTE', '2026-11-08', '00000000104');
INSERT INTO public.resultado_exame VALUES (16, 'HBV', 'NAO_REAGENTE', '2026-11-11', '00000000103');
INSERT INTO public.resultado_exame VALUES (1, 'HCV', 'NAO_REAGENTE', '2026-09-03', '00000000104');
INSERT INTO public.resultado_exame VALUES (2, 'HCV', 'NAO_REAGENTE', '2026-10-12', '00000000103');
INSERT INTO public.resultado_exame VALUES (3, 'HCV', 'NAO_REAGENTE', '2026-10-22', '00000000104');
INSERT INTO public.resultado_exame VALUES (4, 'HCV', 'NAO_REAGENTE', '2026-11-04', '00000000103');
INSERT INTO public.resultado_exame VALUES (5, 'HCV', 'NAO_REAGENTE', '2026-11-07', '00000000104');
INSERT INTO public.resultado_exame VALUES (6, 'HCV', 'NAO_REAGENTE', '2026-11-12', '00000000103');
INSERT INTO public.resultado_exame VALUES (7, 'HCV', 'NAO_REAGENTE', '2026-11-14', '00000000104');
INSERT INTO public.resultado_exame VALUES (8, 'HCV', 'NAO_REAGENTE', '2026-11-18', '00000000103');
INSERT INTO public.resultado_exame VALUES (10, 'HCV', 'NAO_REAGENTE', '2026-11-20', '00000000103');
INSERT INTO public.resultado_exame VALUES (11, 'HCV', 'NAO_REAGENTE', '2026-11-21', '00000000104');
INSERT INTO public.resultado_exame VALUES (14, 'HCV', 'NAO_REAGENTE', '2026-11-06', '00000000103');
INSERT INTO public.resultado_exame VALUES (15, 'HCV', 'NAO_REAGENTE', '2026-11-08', '00000000104');
INSERT INTO public.resultado_exame VALUES (16, 'HCV', 'NAO_REAGENTE', '2026-11-11', '00000000103');
INSERT INTO public.resultado_exame VALUES (1, 'HTLV', 'NAO_REAGENTE', '2026-09-03', '00000000104');
INSERT INTO public.resultado_exame VALUES (2, 'HTLV', 'NAO_REAGENTE', '2026-10-12', '00000000103');
INSERT INTO public.resultado_exame VALUES (3, 'HTLV', 'NAO_REAGENTE', '2026-10-22', '00000000104');
INSERT INTO public.resultado_exame VALUES (4, 'HTLV', 'NAO_REAGENTE', '2026-11-04', '00000000103');
INSERT INTO public.resultado_exame VALUES (5, 'HTLV', 'NAO_REAGENTE', '2026-11-07', '00000000104');
INSERT INTO public.resultado_exame VALUES (6, 'HTLV', 'NAO_REAGENTE', '2026-11-12', '00000000103');
INSERT INTO public.resultado_exame VALUES (7, 'HTLV', 'NAO_REAGENTE', '2026-11-14', '00000000104');
INSERT INTO public.resultado_exame VALUES (8, 'HTLV', 'NAO_REAGENTE', '2026-11-18', '00000000103');
INSERT INTO public.resultado_exame VALUES (10, 'HTLV', 'NAO_REAGENTE', '2026-11-20', '00000000103');
INSERT INTO public.resultado_exame VALUES (11, 'HTLV', 'NAO_REAGENTE', '2026-11-21', '00000000104');
INSERT INTO public.resultado_exame VALUES (14, 'HTLV', 'NAO_REAGENTE', '2026-11-06', '00000000103');
INSERT INTO public.resultado_exame VALUES (15, 'HTLV', 'NAO_REAGENTE', '2026-11-08', '00000000104');
INSERT INTO public.resultado_exame VALUES (16, 'HTLV', 'NAO_REAGENTE', '2026-11-11', '00000000103');
INSERT INTO public.resultado_exame VALUES (1, 'CHAGAS', 'NAO_REAGENTE', '2026-09-03', '00000000104');
INSERT INTO public.resultado_exame VALUES (2, 'CHAGAS', 'NAO_REAGENTE', '2026-10-12', '00000000103');
INSERT INTO public.resultado_exame VALUES (3, 'CHAGAS', 'NAO_REAGENTE', '2026-10-22', '00000000104');
INSERT INTO public.resultado_exame VALUES (4, 'CHAGAS', 'NAO_REAGENTE', '2026-11-04', '00000000103');
INSERT INTO public.resultado_exame VALUES (5, 'CHAGAS', 'NAO_REAGENTE', '2026-11-07', '00000000104');
INSERT INTO public.resultado_exame VALUES (6, 'CHAGAS', 'NAO_REAGENTE', '2026-11-12', '00000000103');
INSERT INTO public.resultado_exame VALUES (7, 'CHAGAS', 'NAO_REAGENTE', '2026-11-14', '00000000104');
INSERT INTO public.resultado_exame VALUES (8, 'CHAGAS', 'NAO_REAGENTE', '2026-11-18', '00000000103');
INSERT INTO public.resultado_exame VALUES (10, 'CHAGAS', 'NAO_REAGENTE', '2026-11-20', '00000000103');
INSERT INTO public.resultado_exame VALUES (11, 'CHAGAS', 'NAO_REAGENTE', '2026-11-21', '00000000104');
INSERT INTO public.resultado_exame VALUES (14, 'CHAGAS', 'NAO_REAGENTE', '2026-11-06', '00000000103');
INSERT INTO public.resultado_exame VALUES (15, 'CHAGAS', 'NAO_REAGENTE', '2026-11-08', '00000000104');
INSERT INTO public.resultado_exame VALUES (16, 'CHAGAS', 'NAO_REAGENTE', '2026-11-11', '00000000103');
INSERT INTO public.resultado_exame VALUES (1, 'SIFILIS', 'NAO_REAGENTE', '2026-09-03', '00000000104');
INSERT INTO public.resultado_exame VALUES (2, 'SIFILIS', 'NAO_REAGENTE', '2026-10-12', '00000000103');
INSERT INTO public.resultado_exame VALUES (3, 'SIFILIS', 'NAO_REAGENTE', '2026-10-22', '00000000104');
INSERT INTO public.resultado_exame VALUES (4, 'SIFILIS', 'NAO_REAGENTE', '2026-11-04', '00000000103');
INSERT INTO public.resultado_exame VALUES (5, 'SIFILIS', 'NAO_REAGENTE', '2026-11-07', '00000000104');
INSERT INTO public.resultado_exame VALUES (6, 'SIFILIS', 'NAO_REAGENTE', '2026-11-12', '00000000103');
INSERT INTO public.resultado_exame VALUES (7, 'SIFILIS', 'NAO_REAGENTE', '2026-11-14', '00000000104');
INSERT INTO public.resultado_exame VALUES (8, 'SIFILIS', 'NAO_REAGENTE', '2026-11-18', '00000000103');
INSERT INTO public.resultado_exame VALUES (10, 'SIFILIS', 'NAO_REAGENTE', '2026-11-20', '00000000103');
INSERT INTO public.resultado_exame VALUES (11, 'SIFILIS', 'NAO_REAGENTE', '2026-11-21', '00000000104');
INSERT INTO public.resultado_exame VALUES (14, 'SIFILIS', 'NAO_REAGENTE', '2026-11-06', '00000000103');
INSERT INTO public.resultado_exame VALUES (15, 'SIFILIS', 'NAO_REAGENTE', '2026-11-08', '00000000104');
INSERT INTO public.resultado_exame VALUES (16, 'SIFILIS', 'NAO_REAGENTE', '2026-11-11', '00000000103');
INSERT INTO public.resultado_exame VALUES (9, 'HIV', 'NAO_REAGENTE', '2026-11-05', '00000000104');
INSERT INTO public.resultado_exame VALUES (9, 'HBV', 'NAO_REAGENTE', '2026-11-05', '00000000104');
INSERT INTO public.resultado_exame VALUES (9, 'HCV', 'REAGENTE', '2026-11-05', '00000000104');
INSERT INTO public.resultado_exame VALUES (9, 'HTLV', 'NAO_REAGENTE', '2026-11-05', '00000000104');
INSERT INTO public.resultado_exame VALUES (9, 'CHAGAS', 'NAO_REAGENTE', '2026-11-05', '00000000104');
INSERT INTO public.resultado_exame VALUES (9, 'SIFILIS', 'NAO_REAGENTE', '2026-11-05', '00000000104');
INSERT INTO public.resultado_exame VALUES (12, 'HIV', 'NAO_REAGENTE', '2026-11-22', '00000000103');
INSERT INTO public.resultado_exame VALUES (12, 'HBV', 'NAO_REAGENTE', '2026-11-22', '00000000103');


--
-- Data for Name: solicitacao; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.solicitacao VALUES (1, '00000000000101', '2026-10-15 13:00:00', 'URGENCIA', 'Dr. Tiago Moura (CRM-SC 11111)', 'ATENDIDA');
INSERT INTO public.solicitacao VALUES (2, '00000000000101', '2026-11-05 22:40:00', 'EMERGENCIA', 'Dra. Vera Antunes (CRM-SC 22222)', 'PARCIAL');
INSERT INTO public.solicitacao VALUES (3, '00000000000103', '2026-11-22 10:00:00', 'ROTINA', 'Dr. Saulo Reis (CRM-SC 33333)', 'ABERTA');


--
-- Data for Name: telefone_pessoa; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.telefone_pessoa VALUES ('00000000101', '47990000101');
INSERT INTO public.telefone_pessoa VALUES ('00000000101', '4730000101');
INSERT INTO public.telefone_pessoa VALUES ('00000000102', '48990000102');
INSERT INTO public.telefone_pessoa VALUES ('00000000103', '47990000103');
INSERT INTO public.telefone_pessoa VALUES ('00000000104', '48990000104');
INSERT INTO public.telefone_pessoa VALUES ('00000000105', '47990000105');
INSERT INTO public.telefone_pessoa VALUES ('00000000201', '47990000201');
INSERT INTO public.telefone_pessoa VALUES ('00000000202', '47990000202');
INSERT INTO public.telefone_pessoa VALUES ('00000000203', '47990000203');
INSERT INTO public.telefone_pessoa VALUES ('00000000204', '47990000204');
INSERT INTO public.telefone_pessoa VALUES ('00000000206', '48990000206');
INSERT INTO public.telefone_pessoa VALUES ('00000000207', '48990000207');
INSERT INTO public.telefone_pessoa VALUES ('00000000209', '48990000209');
INSERT INTO public.telefone_pessoa VALUES ('00000000209', '4830000209');
INSERT INTO public.telefone_pessoa VALUES ('00000000211', '48990000211');


--
-- Data for Name: tipo_exame; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.tipo_exame VALUES ('HIV', 'HIV 1 e 2', 'Sorologia + NAT');
INSERT INTO public.tipo_exame VALUES ('HBV', 'Hepatite B (HBsAg e anti-HBc)', 'Sorologia + NAT');
INSERT INTO public.tipo_exame VALUES ('HCV', 'Hepatite C', 'Sorologia + NAT');
INSERT INTO public.tipo_exame VALUES ('HTLV', 'HTLV I e II', 'Sorologia');
INSERT INTO public.tipo_exame VALUES ('CHAGAS', 'Doença de Chagas', 'Sorologia');
INSERT INTO public.tipo_exame VALUES ('SIFILIS', 'Sífilis', 'Sorologia');


--
-- Data for Name: triagem; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.triagem VALUES (1, '00000000201', '00000000101', 2, '2026-09-01 08:30:00', 78.00, 120, 80, 14.8, 36.5, 'APTO', NULL, NULL);
INSERT INTO public.triagem VALUES (2, '00000000202', '00000000101', 2, '2026-10-10 09:00:00', 62.00, 115, 75, 13.1, 36.4, 'APTO', NULL, NULL);
INSERT INTO public.triagem VALUES (3, '00000000203', '00000000105', 3, '2026-10-20 10:00:00', 85.00, 125, 82, 15.2, 36.6, 'APTO', NULL, NULL);
INSERT INTO public.triagem VALUES (4, '00000000204', '00000000101', 2, '2026-11-02 08:45:00', 58.00, 110, 70, 12.9, 36.3, 'APTO', NULL, NULL);
INSERT INTO public.triagem VALUES (5, '00000000205', '00000000105', 3, '2026-11-05 14:10:00', 70.00, 118, 78, 14.0, 36.5, 'APTO', NULL, NULL);
INSERT INTO public.triagem VALUES (6, '00000000206', '00000000102', 1, '2026-11-10 09:30:00', 66.00, 122, 80, 13.4, 36.7, 'APTO', NULL, NULL);
INSERT INTO public.triagem VALUES (7, '00000000207', '00000000102', 1, '2026-11-12 10:15:00', 90.00, 130, 85, 15.0, 36.4, 'APTO', NULL, NULL);
INSERT INTO public.triagem VALUES (8, '00000000208', '00000000101', 2, '2026-11-16 11:00:00', 55.00, 108, 70, 12.7, 36.2, 'APTO', NULL, NULL);
INSERT INTO public.triagem VALUES (9, '00000000209', '00000000102', 1, '2026-11-03 08:00:00', 80.00, 120, 80, 14.5, 36.5, 'APTO', NULL, NULL);
INSERT INTO public.triagem VALUES (10, '00000000210', '00000000105', 3, '2026-11-18 15:00:00', 60.00, 112, 74, 13.0, 36.6, 'APTO', NULL, NULL);
INSERT INTO public.triagem VALUES (11, '00000000211', '00000000102', 1, '2026-11-19 09:00:00', 74.00, 128, 84, 14.1, 36.5, 'APTO', NULL, NULL);
INSERT INTO public.triagem VALUES (12, '00000000101', '00000000105', 3, '2026-11-20 16:30:00', 64.00, 116, 76, 13.6, 36.4, 'APTO', NULL, NULL);
INSERT INTO public.triagem VALUES (13, '00000000212', '00000000101', 2, '2026-11-21 10:00:00', 57.00, 110, 72, 11.8, 36.5, 'INAPTO', 'Hemoglobina abaixo do mínimo', 'TEMPORARIA');
INSERT INTO public.triagem VALUES (14, '00000000201', '00000000101', 2, '2026-11-22 08:30:00', 79.00, 121, 79, 14.9, 36.5, 'APTO', NULL, NULL);
INSERT INTO public.triagem VALUES (15, '00000000203', '00000000105', 3, '2026-11-23 09:00:00', 85.00, 124, 80, 15.0, 36.6, 'INAPTO', 'Intervalo mínimo entre doações não cumprido', 'TEMPORARIA');
INSERT INTO public.triagem VALUES (16, '00000000213', '00000000102', 1, '2026-11-04 09:00:00', 82.00, 124, 80, 15.1, 36.5, 'APTO', NULL, NULL);
INSERT INTO public.triagem VALUES (17, '00000000214', '00000000101', 2, '2026-11-06 10:00:00', 68.00, 114, 74, 13.3, 36.4, 'APTO', NULL, NULL);
INSERT INTO public.triagem VALUES (18, '00000000215', '00000000102', 1, '2026-11-09 08:40:00', 76.00, 126, 82, 14.6, 36.6, 'APTO', NULL, NULL);


--
-- Data for Name: unidade; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.unidade VALUES (1, 'Hemocentro Coordenador VidaSangue', 'COORDENADOR', 'Av. Central', '1000', 'Florianópolis', 'SC', '4830000001', 120);
INSERT INTO public.unidade VALUES (2, 'Hemocentro Regional Norte', 'REGIONAL', 'Rua das Palmeiras', '250', 'Joinville', 'SC', '4730000002', 80);
INSERT INTO public.unidade VALUES (3, 'Posto de Coleta Vale', 'POSTO', 'Rua XV de Novembro', '42', 'Blumenau', 'SC', '4730000003', 30);


--
-- Name: doacao_numero_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.doacao_numero_seq', 16, true);


--
-- Name: solicitacao_numero_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.solicitacao_numero_seq', 3, true);


--
-- Name: triagem_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.triagem_id_seq', 18, true);


--
-- Name: unidade_codigo_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.unidade_codigo_seq', 3, true);


--
-- Name: bolsa bolsa_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bolsa
    ADD CONSTRAINT bolsa_pkey PRIMARY KEY (numero_doacao, sequencial);


--
-- Name: doacao doacao_id_triagem_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.doacao
    ADD CONSTRAINT doacao_id_triagem_key UNIQUE (id_triagem);


--
-- Name: doacao doacao_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.doacao
    ADD CONSTRAINT doacao_pkey PRIMARY KEY (numero);


--
-- Name: doador doador_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.doador
    ADD CONSTRAINT doador_pkey PRIMARY KEY (cpf);


--
-- Name: envio envio_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.envio
    ADD CONSTRAINT envio_pkey PRIMARY KEY (numero_doacao, sequencial_bolsa);


--
-- Name: hospital hospital_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hospital
    ADD CONSTRAINT hospital_pkey PRIMARY KEY (cnpj);


--
-- Name: item_solicitacao item_solicitacao_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_solicitacao
    ADD CONSTRAINT item_solicitacao_pkey PRIMARY KEY (numero_solicitacao, sequencial);


--
-- Name: pessoa pessoa_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pessoa
    ADD CONSTRAINT pessoa_pkey PRIMARY KEY (cpf);


--
-- Name: profissional profissional_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profissional
    ADD CONSTRAINT profissional_pkey PRIMARY KEY (cpf);


--
-- Name: profissional profissional_registro_conselho_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profissional
    ADD CONSTRAINT profissional_registro_conselho_key UNIQUE (registro_conselho);


--
-- Name: resultado_exame resultado_exame_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resultado_exame
    ADD CONSTRAINT resultado_exame_pkey PRIMARY KEY (numero_doacao, cod_exame);


--
-- Name: solicitacao solicitacao_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.solicitacao
    ADD CONSTRAINT solicitacao_pkey PRIMARY KEY (numero);


--
-- Name: telefone_pessoa telefone_pessoa_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.telefone_pessoa
    ADD CONSTRAINT telefone_pessoa_pkey PRIMARY KEY (cpf, telefone);


--
-- Name: tipo_exame tipo_exame_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tipo_exame
    ADD CONSTRAINT tipo_exame_pkey PRIMARY KEY (codigo);


--
-- Name: triagem triagem_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.triagem
    ADD CONSTRAINT triagem_pkey PRIMARY KEY (id);


--
-- Name: unidade unidade_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.unidade
    ADD CONSTRAINT unidade_pkey PRIMARY KEY (codigo);


--
-- Name: bolsa bolsa_cod_unidade_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bolsa
    ADD CONSTRAINT bolsa_cod_unidade_fkey FOREIGN KEY (cod_unidade) REFERENCES public.unidade(codigo);


--
-- Name: bolsa bolsa_numero_doacao_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bolsa
    ADD CONSTRAINT bolsa_numero_doacao_fkey FOREIGN KEY (numero_doacao) REFERENCES public.doacao(numero) ON DELETE CASCADE;


--
-- Name: doacao doacao_cpf_profissional_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.doacao
    ADD CONSTRAINT doacao_cpf_profissional_fkey FOREIGN KEY (cpf_profissional) REFERENCES public.profissional(cpf);


--
-- Name: doacao doacao_id_triagem_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.doacao
    ADD CONSTRAINT doacao_id_triagem_fkey FOREIGN KEY (id_triagem) REFERENCES public.triagem(id);


--
-- Name: doador doador_cpf_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.doador
    ADD CONSTRAINT doador_cpf_fkey FOREIGN KEY (cpf) REFERENCES public.pessoa(cpf) ON DELETE CASCADE;


--
-- Name: envio envio_cpf_profissional_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.envio
    ADD CONSTRAINT envio_cpf_profissional_fkey FOREIGN KEY (cpf_profissional) REFERENCES public.profissional(cpf);


--
-- Name: envio envio_numero_doacao_sequencial_bolsa_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.envio
    ADD CONSTRAINT envio_numero_doacao_sequencial_bolsa_fkey FOREIGN KEY (numero_doacao, sequencial_bolsa) REFERENCES public.bolsa(numero_doacao, sequencial);


--
-- Name: envio envio_numero_solicitacao_sequencial_item_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.envio
    ADD CONSTRAINT envio_numero_solicitacao_sequencial_item_fkey FOREIGN KEY (numero_solicitacao, sequencial_item) REFERENCES public.item_solicitacao(numero_solicitacao, sequencial);


--
-- Name: item_solicitacao item_solicitacao_numero_solicitacao_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_solicitacao
    ADD CONSTRAINT item_solicitacao_numero_solicitacao_fkey FOREIGN KEY (numero_solicitacao) REFERENCES public.solicitacao(numero) ON DELETE CASCADE;


--
-- Name: profissional profissional_cod_unidade_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profissional
    ADD CONSTRAINT profissional_cod_unidade_fkey FOREIGN KEY (cod_unidade) REFERENCES public.unidade(codigo);


--
-- Name: profissional profissional_cpf_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profissional
    ADD CONSTRAINT profissional_cpf_fkey FOREIGN KEY (cpf) REFERENCES public.pessoa(cpf) ON DELETE CASCADE;


--
-- Name: resultado_exame resultado_exame_cod_exame_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resultado_exame
    ADD CONSTRAINT resultado_exame_cod_exame_fkey FOREIGN KEY (cod_exame) REFERENCES public.tipo_exame(codigo);


--
-- Name: resultado_exame resultado_exame_cpf_profissional_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resultado_exame
    ADD CONSTRAINT resultado_exame_cpf_profissional_fkey FOREIGN KEY (cpf_profissional) REFERENCES public.profissional(cpf);


--
-- Name: resultado_exame resultado_exame_numero_doacao_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resultado_exame
    ADD CONSTRAINT resultado_exame_numero_doacao_fkey FOREIGN KEY (numero_doacao) REFERENCES public.doacao(numero) ON DELETE CASCADE;


--
-- Name: solicitacao solicitacao_cnpj_hospital_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.solicitacao
    ADD CONSTRAINT solicitacao_cnpj_hospital_fkey FOREIGN KEY (cnpj_hospital) REFERENCES public.hospital(cnpj);


--
-- Name: telefone_pessoa telefone_pessoa_cpf_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.telefone_pessoa
    ADD CONSTRAINT telefone_pessoa_cpf_fkey FOREIGN KEY (cpf) REFERENCES public.pessoa(cpf) ON DELETE CASCADE;


--
-- Name: triagem triagem_cod_unidade_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.triagem
    ADD CONSTRAINT triagem_cod_unidade_fkey FOREIGN KEY (cod_unidade) REFERENCES public.unidade(codigo);


--
-- Name: triagem triagem_cpf_doador_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.triagem
    ADD CONSTRAINT triagem_cpf_doador_fkey FOREIGN KEY (cpf_doador) REFERENCES public.doador(cpf);


--
-- Name: triagem triagem_cpf_profissional_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.triagem
    ADD CONSTRAINT triagem_cpf_profissional_fkey FOREIGN KEY (cpf_profissional) REFERENCES public.profissional(cpf);


--
-- PostgreSQL database dump complete
--


