-- ============================================================================
-- PROJETO: BandasShowsDB - Sistema Catálogo de Bandas e Shows
-- ARQUIVO: script-ddl.sql
-- DESCRIÇÃO: Criação e evolução da estrutura física do banco de dados (DDL)
-- ============================================================================

-- Remove o banco 'BandasShowsDB' se ele já existir, permitindo recriar do zero sem conflito.
DROP DATABASE IF EXISTS BandasShowsDB;
-- Cria um novo banco de dados vazio chamado 'BandasShowsDB' com suporte a acentuação e emojis.
CREATE DATABASE BandasShowsDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-- Seleciona 'BandasShowsDB' como o banco ativo para os próximos comandos.
USE BandasShowsDB;

-- ============================================================================
-- 1. TABELAS BASE (INDEPENDENTES)
-- Não possuem chaves estrangeiras; servem como base para outras tabelas.
-- ============================================================================

-- Tabela que armazena os gêneros musicais para classificação das bandas.
CREATE TABLE GeneroMusical (
    id_genero INT UNSIGNED AUTO_INCREMENT,       -- Chave primária numérica gerada automaticamente.
    nome_genero VARCHAR(50) NOT NULL,            -- Nome do gênero musical obrigatório (até 50 caracteres).
    descricao VARCHAR(200) NOT NULL,             -- Descrição detalhada do estilo musical.
    origem_historica VARCHAR(80) DEFAULT 'Não informada', -- Origem histórica (valor padrão caso omitida).
    ativo BOOLEAN NOT NULL DEFAULT TRUE,         -- Indica se o gênero está ativo para novos cadastros.
    PRIMARY KEY (id_genero),                     -- Define id_genero como chave primária.
    CONSTRAINT uk_genero_nome UNIQUE (nome_genero) -- Impede dois gêneros com o mesmo nome.
);

-- Tabela que armazena os espaços físicos aptos a receber eventos.
CREATE TABLE LocalEvento (
    id_local INT UNSIGNED AUTO_INCREMENT,        -- Chave primária numérica do local de evento.
    nome_local VARCHAR(100) NOT NULL,            -- Nome da casa de show, teatro ou arena.
    capacidade INT UNSIGNED NOT NULL,            -- Capacidade máxima de público (inteiro positivo).
    cidade VARCHAR(60) NOT NULL,                 -- Cidade onde o local está situado.
    estado CHAR(2) NOT NULL,                     -- Sigla da unidade federativa (ex.: RJ, SP).
    tipo_espaco VARCHAR(40) NOT NULL DEFAULT 'Casa de Shows', -- Tipo do espaço com valor padrão.
    PRIMARY KEY (id_local),                      -- Define id_local como chave primária.
    CONSTRAINT chk_local_capacidade CHECK (capacidade > 0) -- Garante capacidade maior que zero.
);

-- Tabela que armazena as empresas e marcas parceiras patrocinadoras.
CREATE TABLE Patrocinador (
    id_patrocinador INT UNSIGNED AUTO_INCREMENT, -- Chave primária numérica do patrocinador.
    nome_empresa VARCHAR(100) NOT NULL,          -- Razão social ou nome fantasia da empresa.
    cnpj CHAR(14) NOT NULL,                      -- CNPJ fixo de 14 dígitos obrigatório.
    segmento VARCHAR(60) NOT NULL,               -- Segmento de atuação da marca parceira.
    email_contato VARCHAR(100) NOT NULL,         -- E-mail corporativo para contato obrigatório.
    PRIMARY KEY (id_patrocinador),               -- Define id_patrocinador como chave primária.
    CONSTRAINT uk_patrocinador_cnpj UNIQUE (cnpj),           -- Impede CNPJ duplicado.
    CONSTRAINT uk_patrocinador_email UNIQUE (email_contato)  -- Impede e-mail duplicado.
);

-- ============================================================================
-- 2. TABELAS DEPENDENTES (COM CHAVES ESTRANGEIRAS)
-- Dependem de registros previamente existentes nas tabelas base.
-- ============================================================================

-- Tabela que armazena as bandas cadastradas no sistema.
CREATE TABLE Banda (
    id_banda INT UNSIGNED AUTO_INCREMENT,        -- Chave primária numérica da banda.
    nome_banda VARCHAR(100) NOT NULL,            -- Nome oficial da banda obrigatório.
    ano_formacao YEAR NOT NULL,                  -- Ano de formação do grupo musical.
    cidade_origem VARCHAR(60) NOT NULL,          -- Cidade de origem da banda.
    cache_base DECIMAL(10,2) NOT NULL DEFAULT 1500.00, -- Cachê base padrão para apresentações.
    id_genero INT UNSIGNED NOT NULL,             -- Chave estrangeira vinculada ao gênero musical.
    PRIMARY KEY (id_banda),                      -- Define id_banda como chave primária.
    CONSTRAINT uk_banda_nome UNIQUE (nome_banda),-- Impede duas bandas com o mesmo nome.
    CONSTRAINT chk_banda_cache CHECK (cache_base >= 0), -- Impede cachê negativo.
    CONSTRAINT fk_banda_genero
        FOREIGN KEY (id_genero) REFERENCES GeneroMusical(id_genero) -- Garante gênero válido.
);

-- Tabela que armazena os músicos integrantes de cada banda.
CREATE TABLE Integrante (
    id_integrante INT UNSIGNED AUTO_INCREMENT,   -- Chave primária numérica do integrante.
    nome_integrante VARCHAR(100) NOT NULL,       -- Nome completo do músico obrigatório.
    cpf CHAR(11) NOT NULL,                       -- CPF fixo de 11 dígitos obrigatório.
    instrumento VARCHAR(50) NOT NULL,            -- Instrumento principal executado.
    telefone VARCHAR(20) NOT NULL,               -- Telefone de contato do músico.
    data_entrada DATE NOT NULL,                  -- Data de entrada do músico na banda.
    id_banda INT UNSIGNED NOT NULL,              -- Chave estrangeira vinculada à banda.
    PRIMARY KEY (id_integrante),                 -- Define id_integrante como chave primária.
    CONSTRAINT uk_integrante_cpf UNIQUE (cpf),   -- Impede CPF duplicado entre músicos.
    CONSTRAINT fk_integrante_banda
        FOREIGN KEY (id_banda) REFERENCES Banda(id_banda)
        ON DELETE CASCADE                        -- Remove integrantes se a banda for excluída.
);

-- Tabela que armazena o inventário de equipamentos pertencentes a um local.
CREATE TABLE EquipamentoSom (
    id_equipamento INT UNSIGNED AUTO_INCREMENT,  -- Chave primária numérica do equipamento.
    nome_equipamento VARCHAR(100) NOT NULL,      -- Nome ou modelo do equipamento.
    categoria VARCHAR(50) NOT NULL,              -- Categoria técnica (ex.: Áudio, Iluminação).
    quantidade INT UNSIGNED NOT NULL DEFAULT 1,  -- Quantidade disponível no local.
    estado_conservacao VARCHAR(30) NOT NULL DEFAULT 'Bom', -- Estado de conservação atual.
    id_local INT UNSIGNED NOT NULL,              -- Chave estrangeira vinculada ao local.
    PRIMARY KEY (id_equipamento),                -- Define id_equipamento como chave primária.
    CONSTRAINT chk_equip_qtd CHECK (quantidade > 0), -- Garante quantidade mínima de 1 item.
    CONSTRAINT fk_equipamento_local
        FOREIGN KEY (id_local) REFERENCES LocalEvento(id_local)
        ON DELETE CASCADE                        -- Remove equipamentos se o local for excluído.
);

-- Tabela que armazena os shows agendados, realizados ou cancelados.
CREATE TABLE ShowEvento (
    id_show INT UNSIGNED AUTO_INCREMENT,         -- Chave primária numérica do show.
    titulo_evento VARCHAR(120) NOT NULL,         -- Título oficial da apresentação/evento.
    data_show DATE NOT NULL,                     -- Data agendada para o show.
    horario_abertura TIME NOT NULL DEFAULT '20:00:00', -- Horário de abertura dos portões.
    preco_ingresso DECIMAL(10,2) NOT NULL,       -- Preço unitário do ingresso.
    status_show VARCHAR(30) NOT NULL DEFAULT 'Agendado', -- Situação operacional do evento.
    id_banda INT UNSIGNED NOT NULL,              -- Chave estrangeira para a banda principal.
    id_local INT UNSIGNED NOT NULL,              -- Chave estrangeira para o local do evento.
    PRIMARY KEY (id_show),                       -- Define id_show como chave primária.
    CONSTRAINT chk_show_preco CHECK (preco_ingresso >= 0), -- Impede preço negativo.
    CONSTRAINT chk_show_status CHECK (status_show IN ('Agendado', 'Realizado', 'Cancelado')), -- Restringe status válidos.
    CONSTRAINT fk_show_banda
        FOREIGN KEY (id_banda) REFERENCES Banda(id_banda), -- Garante banda válida.
    CONSTRAINT fk_show_local
        FOREIGN KEY (id_local) REFERENCES LocalEvento(id_local) -- Garante local válido.
);

-- ============================================================================
-- 3. TABELA ASSOCIATIVA (RELACIONAMENTO N:M)
-- Liga shows e patrocinadores registrando cotas e contratos firmados.
-- ============================================================================

-- Tabela associativa entre ShowEvento e Patrocinador.
CREATE TABLE ShowPatrocinio (
    id_show INT UNSIGNED NOT NULL,               -- Parte da PK composta e FK para ShowEvento.
    id_patrocinador INT UNSIGNED NOT NULL,       -- Parte da PK composta e FK para Patrocinador.
    valor_cota DECIMAL(10,2) NOT NULL,           -- Valor financeiro da cota de patrocínio.
    tipo_cota VARCHAR(30) NOT NULL DEFAULT 'Apoio', -- Categoria da cota (ex.: Master, Ouro, Prata).
    data_contrato DATE NOT NULL,                 -- Data de assinatura do contrato.
    PRIMARY KEY (id_show, id_patrocinador),      -- Chave primária composta evita duplicidade.
    CONSTRAINT chk_patrocinio_valor CHECK (valor_cota > 0), -- Garante valor positivo.
    CONSTRAINT fk_sp_show
        FOREIGN KEY (id_show) REFERENCES ShowEvento(id_show)
        ON DELETE CASCADE,                       -- Remove vínculos se o show for excluído.
    CONSTRAINT fk_sp_patrocinador
        FOREIGN KEY (id_patrocinador) REFERENCES Patrocinador(id_patrocinador) -- Garante patrocinador válido.
);

-- ============================================================================
-- ETAPA 1: EVOLUÇÃO DA ESTRUTURA DO BANCO (ALTER TABLE)
-- Ajustes operacionais para auditoria, observações e desativação lógica.
-- ============================================================================

-- 1.1. Alteração na tabela ShowEvento:
-- Adiciona observações operacionais, data da última atualização e amplia precisão do ingresso.
ALTER TABLE ShowEvento
    ADD COLUMN observacao VARCHAR(200) NOT NULL DEFAULT 'Sem observações', -- Registro de ocorrências do show.
    ADD COLUMN data_ultima_atualizacao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP; -- Auditoria automática.

ALTER TABLE ShowEvento
    MODIFY COLUMN preco_ingresso DECIMAL(12, 2) NOT NULL; -- Permite valores de ingresso maiores em festivais.

-- 1.2. Alteração na tabela LocalEvento:
-- Adiciona indicador de status ativo (soft delete) e amplia tamanho do nome do local.
ALTER TABLE LocalEvento
    ADD COLUMN ativo BOOLEAN NOT NULL DEFAULT TRUE; -- Indica se o local está ativo para novos agendamentos.

ALTER TABLE LocalEvento
    MODIFY COLUMN nome_local VARCHAR(150) NOT NULL; -- Permite razão social + unidade ou nomes fantasia longos.
