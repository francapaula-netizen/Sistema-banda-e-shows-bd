-- ============================================================================
-- PROJETO: BandasShowsDB - Sistema Catálogo de Bandas e Shows
-- ARQUIVO: script-dql.sql
-- DESCRIÇÃO: Registra as consultas de investigação (pré-DML) e relatórios
--            gerenciais analíticos (DQL)
-- ============================================================================

-- Seleciona 'BandasShowsDB' como o banco ativo para execução das consultas.
USE BandasShowsDB;

-- ============================================================================
-- ETAPA 2 - PARTE A: INVESTIGAÇÃO PARA OS AJUSTES (UPDATES)
-- Registra as consultas prévias utilizadas para localizar os 8 registros
-- distribuídos em 4 tabelas antes de executar os comandos UPDATE no DML.
-- ============================================================================

-- 1, 2 e 3. Localiza os shows que precisam de atualização de observação, status ou preço.
SELECT id_show, titulo_evento, data_show, preco_ingresso, status_show, observacao
FROM ShowEvento
WHERE id_show IN (1, 2, 3);
-- Resultado encontrado:
-- | id_show | titulo_evento              | data_show  | preco_ingresso | status_show | observacao      |
-- | 1       | Noite do Rock Independente | 2026-03-14 | 60.00          | Realizado   | Sem observações |
-- | 2       | Sarau Maré Alta no Rival   | 2026-04-18 | 50.00          | Realizado   | Sem observações |
-- | 3       | Festival Metal das Gerais  | 2026-06-20 | 80.00          | Agendado    | Sem observações |

-- 4 e 5. Localiza os integrantes que precisam de atualização de telefone e instrumento.
SELECT id_integrante, nome_integrante, instrumento, telefone
FROM Integrante
WHERE id_integrante IN (1, 4);
-- Resultado encontrado:
-- | id_integrante | nome_integrante      | instrumento           | telefone        |
-- | 1             | Lucas Almeida Mendes | Guitarra Solo e Vocal | (11) 98765-4321 |
-- | 4             | Thiago Rocha Martins | Bateria               | (31) 98877-6655 |

-- 6 e 7. Localiza as bandas para reajuste de cachê e correção ortográfica do nome.
SELECT id_banda, nome_banda, cache_base
FROM Banda
WHERE id_banda IN (3, 5);
-- Resultado encontrado:
-- | id_banda | nome_banda      | cache_base |
-- | 3        | Forja de Ferro  | 6000.00    |
-- | 5        | Balanco da Vila | 5000.00    |

-- 8. Localiza o local que terá a coluna 'ativo' (adicionada na Etapa 1) e nome atualizados.
SELECT id_local, nome_local, capacidade, ativo
FROM LocalEvento
WHERE id_local = 3;
-- Resultado encontrado:
-- | id_local | nome_local         | capacidade | ativo |
-- | 3        | Teatro Rival Refit | 450        | 1     |

-- ============================================================================
-- ETAPA 2 - PARTE B: INVESTIGAÇÃO PARA EXCLUSÃO (DELETES)
-- Registra a localização dos 3 registros e a análise de dependências antes
-- da exclusão segura no script-dml.sql.
-- ============================================================================

-- 1. Localiza o vínculo de patrocínio encerrado/inválido (tabela filha ShowPatrocinio).
SELECT id_show, id_patrocinador, valor_cota, tipo_cota
FROM ShowPatrocinio
WHERE id_show = 1 AND id_patrocinador = 3;
-- Resultado encontrado:
-- | id_show | id_patrocinador | valor_cota | tipo_cota     |
-- | 1       | 3               | 2500.00    | Mídia Partner |
-- Análise de impacto: sem vínculos dependentes; exclusão segura.

-- 2. Localiza o equipamento de som retirado de operação (tabela filha EquipamentoSom).
SELECT id_equipamento, nome_equipamento, categoria, id_local
FROM EquipamentoSom
WHERE id_equipamento = 5;
-- Resultado encontrado:
-- | id_equipamento | nome_equipamento                | categoria        | id_local |
-- | 5              | Monitores de Retorno Ativos QSC | Retorno de Palco | 5        |
-- Análise de impacto: sem vínculos dependentes; exclusão segura.

-- 3. Localiza o integrante desligado da banda (tabela filha Integrante).
SELECT id_integrante, nome_integrante, instrumento, id_banda
FROM Integrante
WHERE id_integrante = 2;
-- Resultado encontrado:
-- | id_integrante | nome_integrante        | instrumento    | id_banda |
-- | 2             | Mariana Costa Silveira | Baixo Elétrico | 1        |
-- Análise de impacto: sem vínculos dependentes; exclusão segura.

-- Ordem segura de exclusão (nenhuma tabela aponta FK para estas três):
-- 1º DELETE FROM ShowPatrocinio WHERE id_show = 1 AND id_patrocinador = 3;
-- 2º DELETE FROM EquipamentoSom WHERE id_equipamento = 5;
-- 3º DELETE FROM Integrante WHERE id_integrante = 2;

-- ============================================================================
-- ETAPA 3: RELATÓRIOS GERENCIAIS E ANÁLISES CRUZADAS
-- ============================================================================

-- 3.1. Relatório de Cruzamento Completo (INNER JOIN + ORDER BY)
-- Pergunta de negócio: Quais shows estão registrados no sistema após o saneamento,
-- exibindo a banda, o gênero musical, o local, o preço do ingresso e o status,
-- ordenados da data mais recente para a mais antiga e do maior para o menor valor?
SELECT
    s.id_show,
    s.titulo_evento,
    s.data_show,
    b.nome_banda,
    g.nome_genero,
    l.nome_local,
    l.cidade,
    s.preco_ingresso,
    s.status_show,
    s.observacao
FROM ShowEvento s
INNER JOIN Banda b ON s.id_banda = b.id_banda
INNER JOIN GeneroMusical g ON b.id_genero = g.id_genero
INNER JOIN LocalEvento l ON s.id_local = l.id_local
ORDER BY s.data_show DESC, s.preco_ingresso DESC;
-- Resultado encontrado:
-- | id_show | titulo_evento              | data_show  | nome_banda         | nome_genero      | nome_local                           | cidade         | preco_ingresso | status_show | observacao                                              |
-- | 5       | Roda de Samba Rock na Lapa | 2026-08-22 | Balanço da Vila    | Samba Rock       | Circo Voador                         | Rio de Janeiro | 70.00          | Agendado    | Sem observações                                         |
-- | 4       | Turnê Sul Neon Tropical    | 2026-07-11 | Neon Tropical      | Indie Pop        | Opinião Bar                          | Porto Alegre   | 45.00          | Agendado    | Sem observações                                         |
-- | 3       | Festival Metal das Gerais  | 2026-06-20 | Forja de Ferro     | Heavy Metal      | Autêntica BH                         | Belo Horizonte | 90.00          | Realizado   | Virada de lote aplicada e show realizado com sucesso.   |
-- | 2       | Sarau Maré Alta no Rival   | 2026-04-18 | Maré Alta Acústico | MPB              | Teatro Rival Refit - Centro Cultural | Rio de Janeiro | 50.00          | Realizado   | Apresentação acústica gravada ao vivo.                  |
-- | 1       | Noite do Rock Independente | 2026-03-14 | Ecos do Asfalto    | Rock Alternativo | Audio Club                           | São Paulo      | 60.00          | Realizado   | Show encerrado com lotação máxima e sem incidentes.     |

-- 3.2. Relatório de Ociosidade ou Pendências (LEFT JOIN + WHERE ... IS NULL)
-- Pergunta de negócio: Quais patrocinadores cadastrados no sistema não possuem
-- nenhum contrato de patrocínio ativo vinculado a um show após o expurgo da base?
SELECT
    p.id_patrocinador,
    p.nome_empresa,
    p.segmento,
    p.email_contato
FROM Patrocinador p
LEFT JOIN ShowPatrocinio sp ON p.id_patrocinador = sp.id_patrocinador
WHERE sp.id_show IS NULL
ORDER BY p.nome_empresa ASC;
-- Resultado encontrado:
-- | id_patrocinador | nome_empresa                | segmento            | email_contato                  |
-- | 3               | Rádio Cidade Alternativa FM | Comunicação e Mídia | parcerias@cidadealternativa.fm |

-- 3.3. Relatório de Indicadores e Agrupamento (INNER JOIN + GROUP BY + Agregação)
-- Pergunta de negócio: Qual é o total arrecadado em patrocínios, a quantidade de cotas,
-- o valor médio das cotas e a maior/menor cota fechada por gênero musical?
SELECT
    g.nome_genero,
    COUNT(sp.id_patrocinador) AS qtd_cotas,
    SUM(sp.valor_cota) AS total_patrocinado,
    ROUND(AVG(sp.valor_cota), 2) AS media_cota,
    MAX(sp.valor_cota) AS maior_cota,
    MIN(sp.valor_cota) AS menor_cota
FROM ShowPatrocinio sp
INNER JOIN ShowEvento s ON sp.id_show = s.id_show
INNER JOIN Banda b ON s.id_banda = b.id_banda
INNER JOIN GeneroMusical g ON b.id_genero = g.id_genero
GROUP BY g.nome_genero
ORDER BY total_patrocinado DESC, qtd_cotas DESC;
-- Resultado encontrado:
-- | nome_genero      | qtd_cotas | total_patrocinado | media_cota | maior_cota | menor_cota |
-- | Heavy Metal      | 1         | 7500.00           | 7500.00    | 7500.00    | 7500.00    |
-- | Samba Rock       | 1         | 6000.00           | 6000.00    | 6000.00    | 6000.00    |
-- | Rock Alternativo | 1         | 5000.00           | 5000.00    | 5000.00    | 5000.00    |
-- | Indie Pop        | 1         | 4000.00           | 4000.00    | 4000.00    | 4000.00    |
-- | MPB              | 1         | 3000.00           | 3000.00    | 3000.00    | 3000.00    |
