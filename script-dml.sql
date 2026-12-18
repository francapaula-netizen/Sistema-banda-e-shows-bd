-- ============================================================================
-- PROJETO: BandasShowsDB - Sistema Catálogo de Bandas e Shows
-- ARQUIVO: script-dml.sql
-- DESCRIÇÃO: Registra o povoamento inicial, ajustes operacionais e expurgo (DML)
-- ============================================================================

-- Seleciona 'BandasShowsDB' como o banco ativo para registrar todas as operações seguintes.
USE BandasShowsDB;

-- ----------------------------------------------------------------------------
-- Cenário 1 — Configuração Inicial do Catálogo e Espaços Culturais (Dados Base)
-- Registra os gêneros musicais ('GeneroMusical'), locais ('LocalEvento') e
-- equipamentos de som e luz ('EquipamentoSom') para a temporada de 2026.
-- ----------------------------------------------------------------------------

-- Registra 5 gêneros musicais (id_genero de 1 a 5).
INSERT INTO GeneroMusical (id_genero, nome_genero, descricao, origem_historica, ativo) VALUES
(1, 'Rock Alternativo', 'Vertente independente do rock com foco em guitarras e letras autorais', 'Anos 1980 - Reino Unido/EUA', TRUE), -- Gênero 1
(2, 'MPB', 'Música Popular Brasileira contemporânea e fusões acústicas', 'Anos 1960 - Brasil', TRUE),                                    -- Gênero 2
(3, 'Heavy Metal', 'Som pesado com distorção acentuada e vocais técnicos', 'Final dos anos 1960 - Inglaterra', TRUE),                  -- Gênero 3
(4, 'Indie Pop', 'Pop independente com arranjos eletrônicos e melódicos', 'Anos 1990 - Reino Unido', TRUE),                            -- Gênero 4
(5, 'Samba Rock', 'Fusão rítmica entre samba tradicional, soul e funk', 'Anos 1960 - São Paulo/Brasil', TRUE);                         -- Gênero 5

-- Registra 5 casas de espetáculos e teatros (id_local de 1 a 5).
INSERT INTO LocalEvento (id_local, nome_local, capacidade, cidade, estado, tipo_espaco) VALUES
(1, 'Circo Voador', 2000, 'Rio de Janeiro', 'RJ', 'Lona Cultural / Casa de Shows'), -- Local 1
(2, 'Audio Club', 3200, 'São Paulo', 'SP', 'Casa de Espetáculos'),                  -- Local 2
(3, 'Teatro Rival Refit', 450, 'Rio de Janeiro', 'RJ', 'Teatro'),                   -- Local 3
(4, 'Opinião Bar', 1200, 'Porto Alegre', 'RS', 'Casa de Shows'),                    -- Local 4
(5, 'Autêntica BH', 1500, 'Belo Horizonte', 'MG', 'Casa de Espetáculos');           -- Local 5

-- Registra 5 itens de equipamento técnico vinculados aos locais (id_equipamento de 1 a 5).
INSERT INTO EquipamentoSom (id_equipamento, nome_equipamento, categoria, quantidade, estado_conservacao, id_local) VALUES
(1, 'Mesa Digital Yamaha CL5', 'Áudio / Mixagem', 1, 'Excelente', 1),          -- Equipamento 1 (Local 1)
(2, 'Sistema Line Array JBL VTX', 'Sonorização PA', 2, 'Excelente', 2),        -- Equipamento 2 (Local 2)
(3, 'Kit Microfones Shure SM58/SM57', 'Captação', 12, 'Bom', 3),               -- Equipamento 3 (Local 3)
(4, 'Console de Iluminação GrandMA2', 'Iluminação Cênica', 1, 'Excelente', 4), -- Equipamento 4 (Local 4)
(5, 'Monitores de Retorno Ativos QSC', 'Retorno de Palco', 8, 'Bom', 5);       -- Equipamento 5 (Local 5)

-- ----------------------------------------------------------------------------
-- Cenário 2 — Credenciamento das Bandas Independentes e seus Integrantes
-- Registra as 5 bandas contratadas e os 6 músicos titulares vinculados.
-- ----------------------------------------------------------------------------

-- Registra 5 bandas (id_banda de 1 a 5).
INSERT INTO Banda (id_banda, nome_banda, ano_formacao, cidade_origem, cache_base, id_genero) VALUES
(1, 'Ecos do Asfalto', 2018, 'São Paulo', 4500.00, 1),       -- Banda 1 (Rock Alternativo)
(2, 'Maré Alta Acústico', 2020, 'Rio de Janeiro', 3800.00, 2),-- Banda 2 (MPB)
(3, 'Forja de Ferro', 2015, 'Belo Horizonte', 6000.00, 3),   -- Banda 3 (Heavy Metal)
(4, 'Neon Tropical', 2021, 'Porto Alegre', 3200.00, 4),      -- Banda 4 (Indie Pop)
(5, 'Balanco da Vila', 2017, 'São Paulo', 5000.00, 5);       -- Banda 5 (Samba Rock, nome será corrigido via UPDATE)

-- Registra 6 integrantes (id_integrante de 1 a 6).
INSERT INTO Integrante (id_integrante, nome_integrante, cpf, instrumento, telefone, data_entrada, id_banda) VALUES
(1, 'Lucas Almeida Mendes', '12345678901', 'Guitarra Solo e Vocal', '(11) 98765-4321', '2018-03-10', 1), -- Integrante 1 (Banda 1)
(2, 'Mariana Costa Silveira', '23456789012', 'Baixo Elétrico', '(11) 97654-3210', '2018-04-01', 1),      -- Integrante 2 (Banda 1)
(3, 'Rafael Nunes Ferreira', '34567890123', 'Violão e Voz', '(21) 99876-5432', '2020-01-15', 2),         -- Integrante 3 (Banda 2)
(4, 'Thiago Rocha Martins', '45678901234', 'Bateria', '(31) 98877-6655', '2015-08-20', 3),              -- Integrante 4 (Banda 3)
(5, 'Camila Duarte Ribeiro', '56789012345', 'Sintetizador e Vocal', '(51) 99123-4567', '2021-06-12', 4), -- Integrante 5 (Banda 4)
(6, 'Bruno Henrique Souza', '67890123456', 'Percussão e Cavaco', '(11) 99444-3322', '2017-09-05', 5);    -- Integrante 6 (Banda 5)

-- ----------------------------------------------------------------------------
-- Cenário 3 — Abertura da Agenda de Shows (Realizados e Futuros)
-- Lança o calendário oficial de apresentações do semestre.
-- ----------------------------------------------------------------------------

-- Registra 5 shows (id_show de 1 a 5).
INSERT INTO ShowEvento (id_show, titulo_evento, data_show, horario_abertura, preco_ingresso, status_show, id_banda, id_local) VALUES
(1, 'Noite do Rock Independente', '2026-03-14', '21:00:00', 60.00, 'Realizado', 1, 2), -- Show 1 (Realizado)
(2, 'Sarau Maré Alta no Rival', '2026-04-18', '19:30:00', 50.00, 'Realizado', 2, 3),   -- Show 2 (Realizado)
(3, 'Festival Metal das Gerais', '2026-06-20', '20:00:00', 80.00, 'Agendado', 3, 5),   -- Show 3 (Agendado)
(4, 'Turnê Sul Neon Tropical', '2026-07-11', '22:00:00', 45.00, 'Agendado', 4, 4),     -- Show 4 (Agendado)
(5, 'Roda de Samba Rock na Lapa', '2026-08-22', '21:30:00', 70.00, 'Agendado', 5, 1);  -- Show 5 (Agendado)

-- ----------------------------------------------------------------------------
-- Cenário 4 — Captação de Patrocinadores e Fechamento de Cotas
-- Registra 5 empresas parceiras e 6 contratos na tabela associativa.
-- ----------------------------------------------------------------------------

-- Registra 5 patrocinadores (id_patrocinador de 1 a 5).
INSERT INTO Patrocinador (id_patrocinador, nome_empresa, cnpj, segmento, email_contato) VALUES
(1, 'Cervejaria Artesanal Lúpulo Vivo', '11222333000181', 'Bebidas', 'eventos@lupulovivo.com.br'),           -- Patrocinador 1
(2, 'Cordas & Amplificadores Brasil', '22333444000192', 'Instrumentos Musicais', 'marketing@cordasbrasil.com.br'), -- Patrocinador 2
(3, 'Rádio Cidade Alternativa FM', '33444555000103', 'Comunicação e Mídia', 'parcerias@cidadealternativa.fm'),     -- Patrocinador 3
(4, 'Estúdio Som & Fita Gravações', '44555666000114', 'Produção Fonográfica', 'contato@somefita.com.br'),          -- Patrocinador 4
(5, 'Energético VoltMax', '55666777000125', 'Bebidas Energéticas', 'patrocinios@voltmax.com.br');                -- Patrocinador 5

-- Registra 6 cotas de patrocínio (relacionamento N:M entre shows e patrocinadores).
INSERT INTO ShowPatrocinio (id_show, id_patrocinador, valor_cota, tipo_cota, data_contrato) VALUES
(1, 1, 5000.00, 'Ouro', '2026-02-10'),           -- Show 1 + Patrocinador 1
(1, 3, 2500.00, 'Mídia Partner', '2026-02-15'),  -- Show 1 + Patrocinador 3 (será expurgada)
(2, 4, 3000.00, 'Prata', '2026-03-20'),          -- Show 2 + Patrocinador 4
(3, 2, 7500.00, 'Master', '2026-05-02'),         -- Show 3 + Patrocinador 2
(4, 5, 4000.00, 'Ouro', '2026-05-28'),           -- Show 4 + Patrocinador 5
(5, 1, 6000.00, 'Master', '2026-06-15');         -- Show 5 + Patrocinador 1

-- ----------------------------------------------------------------------------
-- ETAPA 2 - PARTE A: AUDITORIA E ATUALIZAÇÃO CADASTRAL/OPERACIONAL (8 UPDATEs)
-- Executa 8 ajustes distribuídos em 4 tabelas após investigação prévia.
-- ----------------------------------------------------------------------------

-- 1 a 3. Atualizações na tabela ShowEvento (observações, status e preço).
UPDATE ShowEvento
SET observacao = 'Show encerrado com lotação máxima e sem incidentes.'
WHERE id_show = 1; -- Atualiza observação do show 1

UPDATE ShowEvento
SET observacao = 'Apresentação acústica gravada ao vivo.'
WHERE id_show = 2; -- Atualiza observação do show 2

UPDATE ShowEvento
SET status_show = 'Realizado',
    preco_ingresso = 90.00,
    observacao = 'Virada de lote aplicada e show realizado com sucesso.'
WHERE id_show = 3; -- Conclui show 3 e atualiza valor do ingresso

-- 4 e 5. Atualizações na tabela Integrante (telefone e instrumento).
UPDATE Integrante
SET telefone = '(11) 99988-7766'
WHERE id_integrante = 1; -- Atualiza telefone do integrante 1

UPDATE Integrante
SET instrumento = 'Bateria e Percussão'
WHERE id_integrante = 4; -- Atualiza instrumento do integrante 4

-- 6 e 7. Atualizações na tabela Banda (reajuste de cachê e correção ortográfica).
UPDATE Banda
SET cache_base = 6800.00
WHERE id_banda = 3; -- Reajusta cachê base da banda 3

UPDATE Banda
SET nome_banda = 'Balanço da Vila'
WHERE id_banda = 5; -- Corrige acentuação do nome da banda 5

-- 8. Atualização na tabela LocalEvento (nome completo e status ativo da Etapa 1).
UPDATE LocalEvento
SET nome_local = 'Teatro Rival Refit - Centro Cultural',
    ativo = FALSE
WHERE id_local = 3; -- Desativa logicamente o local 3 e expande seu nome

-- ----------------------------------------------------------------------------
-- ETAPA 2 - PARTE B: EXPURGO DE REGISTROS INVÁLIDOS (3 DELETEs)
-- Remove 3 registros de tabelas filhas respeitando a integridade referencial.
-- ----------------------------------------------------------------------------

-- 1. Remoção de cota de patrocínio encerrada/inválida.
DELETE FROM ShowPatrocinio
WHERE id_show = 1 AND id_patrocinador = 3;

-- 2. Remoção de equipamento de som retirado de operação.
DELETE FROM EquipamentoSom
WHERE id_equipamento = 5;

-- 3. Remoção de integrante desligado da banda.
DELETE FROM Integrante
WHERE id_integrante = 2;
