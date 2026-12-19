-- ============================================================================
-- PROJETO: BandasShowsDB - Sistema Catálogo de Bandas e Shows
-- ARQUIVO: script-ddl.sql
-- DESCRIÇÃO: Criação e evolução da estrutura do banco de dados (DDL)
-- ============================================================================

-- Remove o banco se ele já existir para permitir recriar do zero sem conflito.
DROP DATABASE IF EXISTS BandasShowsDB;
-- Cria o banco com suporte a acentuação e emojis.
CREATE DATABASE BandasShowsDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-- Seleciona o banco ativo para os próximos comandos.
USE BandasShowsDB;

-- ============================================================================
-- 1. TABELAS BASE (INDEPENDENTES)
-- ============================================================================

CREATE TABLE GeneroMusical (
    id_genero INT UNSIGNED AUTO_INCREMENT,
    nome_genero VARCHAR(50) NOT NULL,
    descricao VARCHAR(200) NOT NULL,
    origem_historica VARCHAR(80) DEFAULT 'Não informada',
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (id_genero),
    CONSTRAINT uk_genero_nome UNIQUE (nome_genero)
);

CREATE TABLE LocalEvento (
    id_local INT UNSIGNED AUTO_INCREMENT,
    nome_local VARCHAR(100) NOT NULL,
    capacidade INT UNSIGNED NOT NULL,
    cidade VARCHAR(60) NOT NULL,
    estado CHAR(2) NOT NULL,
    tipo_espaco VARCHAR(40) NOT NULL DEFAULT 'Casa de Shows',
    PRIMARY KEY (id_local),
    CONSTRAINT chk_local_capacidade CHECK (capacidade > 0)
);

CREATE TABLE Patrocinador (
    id_patrocinador INT UNSIGNED AUTO_INCREMENT,
    nome_empresa VARCHAR(100) NOT NULL,
    cnpj CHAR(14) NOT NULL,
    segmento VARCHAR(60) NOT NULL,
    email_contato VARCHAR(100) NOT NULL,
    PRIMARY KEY (id_patrocinador),
    CONSTRAINT uk_patrocinador_cnpj UNIQUE (cnpj),
    CONSTRAINT uk_patrocinador_email UNIQUE (email_contato)
);

-- ============================================================================
-- 2. TABELAS DEPENDENTES (COM CHAVES ESTRANGEIRAS)
-- ============================================================================

CREATE TABLE Banda (
    id_banda INT UNSIGNED AUTO_INCREMENT,
    nome_banda VARCHAR(100) NOT NULL,
    ano_formacao YEAR NOT NULL,
    cidade_origem VARCHAR(60) NOT NULL,
    cache_base DECIMAL(10,2) NOT NULL DEFAULT 1500.00,
    id_genero INT UNSIGNED NOT NULL,
    PRIMARY KEY (id_banda),
    CONSTRAINT uk_banda_nome UNIQUE (nome_banda),
    CONSTRAINT chk_banda_cache CHECK (cache_base >= 0),
    CONSTRAINT fk_banda_genero
        FOREIGN KEY (id_genero) REFERENCES GeneroMusical(id_genero)
);

CREATE TABLE Integrante (
    id_integrante INT UNSIGNED AUTO_INCREMENT,
    nome_integrante VARCHAR(100) NOT NULL,
    cpf CHAR(11) NOT NULL,
    instrumento VARCHAR(50) NOT NULL,
    telefone VARCHAR(20) NOT NULL,
    data_entrada DATE NOT NULL,
    id_banda INT UNSIGNED NOT NULL,
    PRIMARY KEY (id_integrante),
    CONSTRAINT uk_integrante_cpf UNIQUE (cpf),
    CONSTRAINT fk_integrante_banda
        FOREIGN KEY (id_banda) REFERENCES Banda(id_banda)
        ON DELETE CASCADE
);

CREATE TABLE EquipamentoSom (
    id_equipamento INT UNSIGNED AUTO_INCREMENT,
    nome_equipamento VARCHAR(100) NOT NULL,
    categoria VARCHAR(50) NOT NULL,
    quantidade INT UNSIGNED NOT NULL DEFAULT 1,
    estado_conservacao VARCHAR(30) NOT NULL DEFAULT 'Bom',
    id_local INT UNSIGNED NOT NULL,
    PRIMARY KEY (id_equipamento),
    CONSTRAINT chk_equip_qtd CHECK (quantidade > 0),
    CONSTRAINT fk_equipamento_local
        FOREIGN KEY (id_local) REFERENCES LocalEvento(id_local)
        ON DELETE CASCADE
);

CREATE TABLE ShowEvento (
    id_show INT UNSIGNED AUTO_INCREMENT,
    titulo_evento VARCHAR(120) NOT NULL,
    data_show DATE NOT NULL,
    horario_abertura TIME NOT NULL DEFAULT '20:00:00',
    preco_ingresso DECIMAL(10,2) NOT NULL,
    status_show VARCHAR(30) NOT NULL DEFAULT 'Agendado',
    id_banda INT UNSIGNED NOT NULL,
    id_local INT UNSIGNED NOT NULL,
    PRIMARY KEY (id_show),
    CONSTRAINT chk_show_preco CHECK (preco_ingresso >= 0),
    CONSTRAINT chk_show_status CHECK (status_show IN ('Agendado', 'Realizado', 'Cancelado')),
    CONSTRAINT fk_show_banda
        FOREIGN KEY (id_banda) REFERENCES Banda(id_banda),
    CONSTRAINT fk_show_local
        FOREIGN KEY (id_local) REFERENCES LocalEvento(id_local)
);

-- ============================================================================
-- 3. TABELA ASSOCIATIVA (RELACIONAMENTO N:M)
-- ============================================================================

CREATE TABLE ShowPatrocinio (
    id_show INT UNSIGNED NOT NULL,
    id_patrocinador INT UNSIGNED NOT NULL,
    valor_cota DECIMAL(10,2) NOT NULL,
    tipo_cota VARCHAR(30) NOT NULL DEFAULT 'Apoio',
    data_contrato DATE NOT NULL,
    PRIMARY KEY (id_show, id_patrocinador),
    CONSTRAINT chk_patrocinio_valor CHECK (valor_cota > 0),
    CONSTRAINT fk_sp_show
        FOREIGN KEY (id_show) REFERENCES ShowEvento(id_show)
        ON DELETE CASCADE,
    CONSTRAINT fk_sp_patrocinador
        FOREIGN KEY (id_patrocinador) REFERENCES Patrocinador(id_patrocinador)
);

-- ============================================================================
-- ETAPA 1: EVOLUÇÃO DA ESTRUTURA DO BANCO (ALTER TABLE)
-- Ajustes que precisei fazer depois de ver como o sistema funcionaria na prática.
-- ============================================================================

-- 1.1. Alterações na tabela ShowEvento:
-- Adicionei um campo de observação para anotar ocorrências do show e um campo
-- que guarda automaticamente a data e hora da última alteração.
ALTER TABLE ShowEvento
    ADD COLUMN observacao VARCHAR(200) NOT NULL DEFAULT 'Sem observações',
    ADD COLUMN data_ultima_atualizacao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

-- Aumentei a precisão do preço do ingresso porque festivais maiores podem ter valores mais altos.
ALTER TABLE ShowEvento
    MODIFY COLUMN preco_ingresso DECIMAL(12, 2) NOT NULL;

-- 1.2. Alterações na tabela LocalEvento:
-- Adicionei a coluna 'ativo' para poder desativar um local sem precisar apagar o histórico dele.
ALTER TABLE LocalEvento
    ADD COLUMN ativo BOOLEAN NOT NULL DEFAULT TRUE;

-- Aumentei o tamanho de 'nome_local' para caber nomes compostos ou com a unidade/centro cultural.
ALTER TABLE LocalEvento
    MODIFY COLUMN nome_local VARCHAR(150) NOT NULL;
