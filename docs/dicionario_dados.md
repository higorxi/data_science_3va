# Dicionário de dados · Projeto Final · Grupo 8

Tabelas tratadas em `dados/tratados/` e no banco `dados/projeto.db`. Valores em reais (R$), 2025, legislatura 57.

| Tabela | Coluna | Tipo (Pandas) | Origem | Descrição |
|---|---|---|---|---|
| fato_despesa | `id_deputado` | Int64 | API Câmara, despesas | ID do deputado na API (chave para dim_deputado) |
| fato_despesa | `ano, mes, ano_mes` | Int64, string | API Câmara / criada | Competência financeira do lançamento; ano_mes = AAAA-MM |
| fato_despesa | `tipo_despesa` | string | API Câmara (tipoDespesa) | Categoria oficial, em maiúsculas e sem ponto final |
| fato_despesa | `grupo_despesa` | string | Criada pelo grupo | Agrupamento das 21 categorias em 6 grupos (mapa no notebook 01) |
| fato_despesa | `cod_documento` | string | API Câmara (codDocumento) | Código do documento; pode repetir em mais de um registro |
| fato_despesa | `tipo_documento, num_documento` | string | API Câmara | Tipo (nota fiscal, recibo...) e número do documento |
| fato_despesa | `data_documento` | str | API Câmara (dataDocumento) | Data de emissão, texto AAAA-MM-DD; pode diferir da competência |
| fato_despesa | `fornecedor, cnpj_cpf_fornecedor` | string | API Câmara | Nome do fornecedor; CNPJ/CPF só com dígitos (texto) |
| fato_despesa | `valor_documento` | float64 | API Câmara (valorDocumento) | Valor do documento, em R$ |
| fato_despesa | `valor_glosa` | float64 | API Câmara (valorGlosa) | Parte não coberta pela cota, em R$ |
| fato_despesa | `valor_liquido` | float64 | Calculada | valor_documento − valor_glosa, em R$; medida usada em todas as somas |
| fato_despesa | `valor_liquido_api` | float64 | API Câmara (valorLiquido) | Valor líquido como veio na API (sinal invertido na maioria; ver seção 3.1) |
| fato_despesa | `faixa_valor` | category | Criada | Faixa do valor líquido (negativo/zero, até 100, 100 a 1.000, acima de 1.000) |
| fato_despesa | `parcela, ressarcimento, cod_lote` | Int64, string | API Câmara | Controle interno do lançamento; ressarcimento vazio na maioria |
| fato_despesa | `url_documento, tem_link_comprovante` | bool, string | API Câmara / criada | Link do comprovante e indicador de link preenchido |
| dim_deputado | `id_deputado` | Int64 | API Câmara, cadastro | Chave primária |
| dim_deputado | `nome_deputado, nome_civil` | string | API Câmara, cadastro | Nome eleitoral e nome civil |
| dim_deputado | `sexo, escolaridade` | str | API Câmara, cadastro | Atributos do cadastro |
| dim_deputado | `uf` | str | API Câmara, cadastro | Sigla da UF pela qual foi eleito (chave para dim_uf) |
| dim_deputado | `id_partido, partido` | Int64, string | Cadastro + API partidos | Partido atual (último status) e seu ID |
| dim_deputado | `situacao, condicao_eleitoral` | str | API Câmara, cadastro | Exercício/suplência/licença; titular/suplente/efetivado |
| dim_deputado | `partidos_na_legislatura` | int64 | Lista de deputados, agregada | Quantos partidos diferentes o deputado teve na legislatura 57 |
| dim_partido | `id_partido, sigla_partido, nome_partido` | Int64, str | API Câmara, partidos | Partidos com representação na legislatura 57 |
| dim_uf | `codigo_ibge, uf, nome_uf` | int64, str | IBGE, localidades | Código IBGE, sigla e nome da UF |
| dim_uf | `regiao, sigla_regiao` | str | IBGE, localidades | Região geográfica |
| dim_uf | `latitude, longitude, area_km2` | float64 | IBGE, malhas (metadados) | Centroide e área da UF |
| dim_uf | `distancia_brasilia_km` | float64 | Calculada | Distância em linha reta entre o centroide da UF e o do DF (haversine) |

## Views criadas no SQL (notebook 02)

- `vw_deputado_resumo`: uma linha por deputado com despesa: totais, meses com despesa, gasto médio mensal e gasto por grupo. Base da EDA.
- `vw_mensal_regiao`: gasto e deputados ativos por região e mês.