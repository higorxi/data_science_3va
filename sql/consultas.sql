-- =====================================================================
-- Projeto Final · Grupo 8 · CEAP 2025 · Consultas SQL (SQLite >= 3.25)
-- Banco: dados/projeto.db (gerado pelo notebook 02)
-- Tabelas: fato_despesa, dim_deputado, dim_partido, dim_uf
-- Cada bloco começa com "-- @consulta". O notebook 02 lê este arquivo,
-- executa cada consulta e mostra o resultado.
-- Medida de gasto: valor_liquido (documento − glosa), em R$.
-- Gasto médio mensal = gasto do deputado ÷ meses em que ele teve despesa
-- (deputado-mês), para não punir suplentes com mandato parcial.
-- =====================================================================


-- @consulta 01 · Qualidade: ausentes, sinal do valor líquido e linhas repetidas
-- Conta nulos com COUNT(*) - COUNT(coluna) e o caso em que a API trouxe o
-- líquido negativo para um documento positivo (achado da seção 3.1 do notebook 01).
SELECT
    COUNT(*)                                   AS registros,
    COUNT(*) - COUNT(data_documento)           AS sem_data_documento,
    COUNT(*) - COUNT(url_documento)            AS sem_link_comprovante,
    COUNT(*) - COUNT(valor_glosa)              AS sem_glosa,
    SUM(CASE WHEN valor_documento > 0 AND valor_liquido_api < 0 THEN 1 ELSE 0 END) AS liquido_api_com_sinal_invertido,
    ROUND(SUM(valor_liquido), 2)               AS total_liquido_recalculado,
    ROUND(SUM(valor_liquido_api), 2)           AS total_liquido_api
FROM fato_despesa;


-- @consulta 02 · Qualidade: chaves sem par e documentos repetidos
-- LEFT JOIN ... WHERE direita IS NULL encontra deputados sem nenhuma despesa
-- (esperado para suplentes que não assumiram) e despesas sem deputado (erro).
SELECT 'deputados sem despesa em 2025' AS verificacao, COUNT(*) AS quantidade
FROM dim_deputado d
LEFT JOIN fato_despesa f ON f.id_deputado = d.id_deputado
WHERE f.id_deputado IS NULL
UNION ALL
SELECT 'despesas sem deputado', COUNT(*)
FROM fato_despesa f
LEFT JOIN dim_deputado d ON d.id_deputado = f.id_deputado
WHERE d.id_deputado IS NULL
UNION ALL
SELECT 'códigos de documento em mais de um registro', COUNT(*)
FROM (SELECT cod_documento FROM fato_despesa GROUP BY cod_documento HAVING COUNT(*) > 1);


-- @consulta 03 · JOIN de 3 tabelas: gasto por região
-- fato_despesa -> dim_deputado -> dim_uf. Total, deputados com despesa e
-- gasto médio mensal por deputado (total ÷ deputados-mês).
SELECT
    u.regiao,
    COUNT(DISTINCT f.id_deputado)                                   AS deputados_com_despesa,
    COUNT(DISTINCT f.id_deputado || '-' || f.mes)                   AS deputados_mes,
    ROUND(SUM(f.valor_liquido) / 1e6, 2)                            AS total_milhoes,
    ROUND(SUM(f.valor_liquido) / COUNT(DISTINCT f.id_deputado || '-' || f.mes), 0) AS gasto_medio_mensal
FROM fato_despesa f
JOIN dim_deputado d ON d.id_deputado = f.id_deputado
JOIN dim_uf u       ON u.uf = d.uf
GROUP BY u.regiao
ORDER BY gasto_medio_mensal DESC;


-- @consulta 04 · GROUP BY com HAVING: partidos com pelo menos 10 deputados com despesa
-- WHERE filtraria linhas antes de agrupar; HAVING filtra os grupos depois.
SELECT
    p.sigla_partido,
    COUNT(DISTINCT f.id_deputado)                                   AS deputados,
    ROUND(SUM(f.valor_liquido) / COUNT(DISTINCT f.id_deputado || '-' || f.mes), 0) AS gasto_medio_mensal
FROM fato_despesa f
JOIN dim_deputado d ON d.id_deputado = f.id_deputado
JOIN dim_partido p  ON p.id_partido = d.id_partido
GROUP BY p.sigla_partido
HAVING COUNT(DISTINCT f.id_deputado) >= 10
ORDER BY gasto_medio_mensal DESC;


-- @consulta 05 · CASE WHEN: faixas de distância até Brasília
SELECT
    CASE
        WHEN u.distancia_brasilia_km < 700  THEN '1. até 700 km'
        WHEN u.distancia_brasilia_km < 1400 THEN '2. 700 a 1.400 km'
        ELSE                                     '3. acima de 1.400 km'
    END                                                             AS faixa_distancia,
    COUNT(DISTINCT u.uf)                                            AS ufs,
    COUNT(DISTINCT f.id_deputado)                                   AS deputados,
    ROUND(SUM(f.valor_liquido) / COUNT(DISTINCT f.id_deputado || '-' || f.mes), 0) AS gasto_medio_mensal,
    ROUND(100.0 * SUM(CASE WHEN f.grupo_despesa = 'Passagens aéreas' THEN f.valor_liquido ELSE 0 END)
          / SUM(f.valor_liquido), 1)                                AS pct_passagens
FROM fato_despesa f
JOIN dim_deputado d ON d.id_deputado = f.id_deputado
JOIN dim_uf u       ON u.uf = d.uf
GROUP BY faixa_distancia
ORDER BY faixa_distancia;


-- @consulta 06 · CTE: gasto por deputado-mês, resumido por UF
-- A CTE quebra a consulta em etapas: primeiro um valor por deputado e mês,
-- depois a média por UF.
WITH deputado_mes AS (
    SELECT f.id_deputado, f.mes, SUM(f.valor_liquido) AS gasto
    FROM fato_despesa f
    GROUP BY f.id_deputado, f.mes
),
por_uf AS (
    SELECT d.uf, COUNT(DISTINCT dm.id_deputado) AS deputados, AVG(dm.gasto) AS media_deputado_mes,
           MIN(dm.gasto) AS menor_mes, MAX(dm.gasto) AS maior_mes
    FROM deputado_mes dm
    JOIN dim_deputado d ON d.id_deputado = dm.id_deputado
    GROUP BY d.uf
)
SELECT p.uf, u.regiao, u.distancia_brasilia_km, p.deputados,
       ROUND(p.media_deputado_mes, 0) AS gasto_medio_mensal,
       ROUND(p.maior_mes, 0) AS maior_deputado_mes
FROM por_uf p
JOIN dim_uf u ON u.uf = p.uf
ORDER BY gasto_medio_mensal DESC;


-- @consulta 07 · Função de janela RANK: os 3 deputados com maior gasto médio mensal em cada região
-- Só entram deputados com pelo menos 6 meses de despesa, para não comparar mandatos curtos.
WITH resumo AS (
    SELECT f.id_deputado, d.nome_deputado, d.uf, u.regiao,
           COUNT(DISTINCT f.mes) AS meses,
           SUM(f.valor_liquido) / COUNT(DISTINCT f.mes) AS gasto_medio_mensal
    FROM fato_despesa f
    JOIN dim_deputado d ON d.id_deputado = f.id_deputado
    JOIN dim_uf u       ON u.uf = d.uf
    GROUP BY f.id_deputado
    HAVING COUNT(DISTINCT f.mes) >= 6
),
ranking AS (
    SELECT *, RANK() OVER (PARTITION BY regiao ORDER BY gasto_medio_mensal DESC) AS posicao
    FROM resumo
)
SELECT regiao, posicao, nome_deputado, uf, meses, ROUND(gasto_medio_mensal, 0) AS gasto_medio_mensal
FROM ranking
WHERE posicao <= 3
ORDER BY regiao, posicao;


-- @consulta 08 · Funções de janela LAG e soma acumulada: evolução mensal em 2025
WITH mensal AS (
    SELECT ano_mes, SUM(valor_liquido) AS gasto, COUNT(DISTINCT id_deputado) AS deputados_ativos
    FROM fato_despesa
    GROUP BY ano_mes
)
SELECT ano_mes,
       deputados_ativos,
       ROUND(gasto / 1e6, 2)                                            AS gasto_milhoes,
       ROUND((gasto - LAG(gasto) OVER (ORDER BY ano_mes)) / 1e6, 2)    AS variacao_milhoes,
       ROUND(SUM(gasto) OVER (ORDER BY ano_mes) / 1e6, 2)              AS acumulado_milhoes
FROM mensal
ORDER BY ano_mes;


-- @consulta 09 · Data (strftime) e texto (UPPER, TRIM, REPLACE)
-- 9a: quantos documentos foram emitidos em mês diferente da competência.
SELECT
    COUNT(*)                                                                    AS com_data,
    SUM(CASE WHEN strftime('%Y-%m', data_documento) <> ano_mes THEN 1 ELSE 0 END) AS emitidos_em_outro_mes,
    SUM(CASE WHEN strftime('%Y', data_documento) < '2025' THEN 1 ELSE 0 END)     AS emitidos_antes_de_2025
FROM fato_despesa
WHERE data_documento IS NOT NULL;


-- @consulta 10 · Texto: 10 maiores fornecedores de divulgação (nome padronizado)
-- UPPER(TRIM()) junta grafias diferentes do mesmo nome; REPLACE tira pontos de "LTDA." e "S.A.".
-- Cuidado: o UPPER do SQLite só converte letras sem acento ("Serviços" vira "SERVIçOS").
-- Sem os REPLACE das letras acentuadas, o mesmo fornecedor aparecia em duas linhas.
SELECT
    REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
        UPPER(TRIM(fornecedor)),
        'ç', 'Ç'), 'ã', 'Ã'), 'õ', 'Õ'), 'á', 'Á'), 'é', 'É'), 'ó', 'Ó'), '.', '') AS fornecedor_padronizado,
    COUNT(DISTINCT id_deputado)                  AS deputados,
    ROUND(SUM(valor_liquido) / 1e6, 2)           AS total_milhoes
FROM fato_despesa
WHERE grupo_despesa = 'Divulgação'
GROUP BY fornecedor_padronizado
ORDER BY total_milhoes DESC
LIMIT 10;


-- @consulta 11 · VIEW final da EDA: uma linha por deputado com despesa
DROP VIEW IF EXISTS vw_deputado_resumo;
CREATE VIEW vw_deputado_resumo AS
SELECT
    d.id_deputado, d.nome_deputado, d.uf, u.regiao, u.distancia_brasilia_km,
    p.sigla_partido AS partido, d.condicao_eleitoral, d.situacao, d.sexo,
    COUNT(DISTINCT f.mes)                                             AS meses_com_despesa,
    COUNT(*)                                                          AS registros,
    ROUND(SUM(f.valor_liquido), 2)                                    AS gasto_total,
    ROUND(SUM(f.valor_liquido) / COUNT(DISTINCT f.mes), 2)            AS gasto_medio_mensal,
    ROUND(SUM(CASE WHEN f.grupo_despesa = 'Passagens aéreas'         THEN f.valor_liquido ELSE 0 END), 2) AS passagens_aereas,
    ROUND(SUM(CASE WHEN f.grupo_despesa = 'Combustível e locomoção'  THEN f.valor_liquido ELSE 0 END), 2) AS combustivel_locomocao,
    ROUND(SUM(CASE WHEN f.grupo_despesa = 'Divulgação'               THEN f.valor_liquido ELSE 0 END), 2) AS divulgacao,
    ROUND(SUM(CASE WHEN f.grupo_despesa = 'Escritório e estrutura'   THEN f.valor_liquido ELSE 0 END), 2) AS escritorio_estrutura,
    ROUND(SUM(CASE WHEN f.grupo_despesa = 'Alimentação e hospedagem' THEN f.valor_liquido ELSE 0 END), 2) AS alimentacao_hospedagem,
    ROUND(SUM(CASE WHEN f.grupo_despesa = 'Telefonia e correios'     THEN f.valor_liquido ELSE 0 END), 2) AS telefonia_correios
FROM fato_despesa f
JOIN dim_deputado d ON d.id_deputado = f.id_deputado
JOIN dim_uf u       ON u.uf = d.uf
LEFT JOIN dim_partido p ON p.id_partido = d.id_partido
GROUP BY d.id_deputado;
SELECT * FROM vw_deputado_resumo ORDER BY gasto_medio_mensal DESC LIMIT 10;


-- @consulta 12 · VIEW de apoio: gasto mensal por região (gráfico de linha)
DROP VIEW IF EXISTS vw_mensal_regiao;
CREATE VIEW vw_mensal_regiao AS
SELECT
    u.regiao, f.ano_mes,
    COUNT(DISTINCT f.id_deputado)            AS deputados_ativos,
    ROUND(SUM(f.valor_liquido), 2)           AS gasto,
    ROUND(SUM(f.valor_liquido) / COUNT(DISTINCT f.id_deputado), 2) AS gasto_por_deputado_ativo
FROM fato_despesa f
JOIN dim_deputado d ON d.id_deputado = f.id_deputado
JOIN dim_uf u       ON u.uf = d.uf
GROUP BY u.regiao, f.ano_mes;
SELECT * FROM vw_mensal_regiao WHERE regiao = 'Norte' ORDER BY ano_mes;
