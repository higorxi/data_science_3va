# Guia para o resumo executivo e o pitch · Grupo 8

Este guia **não** é o resumo nem o roteiro: pela regra do projeto, **as interpretações da EDA e o resumo executivo precisam ser escritos pelo grupo**,
e qualquer integrante pode ser arguido sobre qualquer parte. Aqui estão a estrutura exigida, os números calculados e um checklist da rubrica.

## 1. Números que vocês vão usar (todos saem dos notebooks)

| O quê | Valor | Onde |
|---|---|---|
| Gasto total da CEAP em 2025 (líquido) | R$ 264,8 milhões | nb 02, consulta 01 |
| Lançamentos / deputados com despesa | 235.726 / 562 | nb 01, seção 2.1 |
| Gasto médio mensal típico (mediana, 6+ meses) | R$ 43.848 por deputado | nb 03, seção 2.2 |
| Maior grupo de despesa | Divulgação: 39% do total (R$ 102,1 mi) | nb 03, gráfico 5 |
| Deslocamento (passagens + combustível/locomoção) | 44,7% do total | nb 03, P2 |
| Efeito da distância (27 UFs) | +R$ 4.863 por mês a cada 1.000 km · r = 0,76 | nb 03, gráfico 2 |
| Efeito da distância (por deputado) | r = 0,40 | nb 03, P1 |
| Região com maior gasto por deputado-mês | Norte, R$ 45.661 (Sudeste: R$ 39.933) | nb 02, consulta 03 |
| UFs no topo / na base | RR R$ 51,8 mil, AC R$ 51,2 mil … DF R$ 35,8 mil | nb 03, gráfico 8 |
| Norte × Centro-Oeste em passagens | R$ 8,6 mil × R$ 2,8 mil por deputado-mês | nb 03, gráfico 6 |
| Diferença entre partidos grandes | maior mediana só 13% acima da menor | nb 03, P4 |
| Janeiro × média dos outros meses | −20% (dezembro: −1%) | nb 03, P5 |
| Achado de qualidade | API com sinal invertido no valor líquido em ~72% dos registros | nb 01, seção 3.1 |

## 2. Antes de escrever: fechem as células ✍️ do notebook 03

Respondam às perguntas das células de interpretação (P1 a P5) e a **conclusão do grupo**. Elas viram a base da Big Idea.
Um ponto que vale investigar antes do pitch: o **limite mensal da cota é diferente para cada UF**. Confiram os valores no site da Câmara
e discutam se a diferença entre regiões é efeito da distância, da regra do teto, ou dos dois.

## 3. Público-alvo e Big Idea (decisão do grupo)

Escolham **uma** pessoa que precisa decidir algo com esses dados. Ideias para discutir (escolham ou criem outra):
- alguém na Câmara que define ou revisa as regras e os limites da cota;
- um órgão ou observatório de controle social que precisa decidir onde concentrar a fiscalização;
- um jornalista ou editor de dados que vai decidir que reportagem fazer.

**Modelo da Big Idea (uma frase):** _[achado principal com um número] + [por que isso importa para o público] + [o que ele deve fazer]._

## 4. Roteiro do pitch (5 a 7 min, todos falam e aparecem)

| Bloco | Tempo | Quem | Slide | O que precisa ter |
|---|---|---|---|---|
| 1 · Gancho | 0:00–0:30 | Integrante 1 | 1 | Um número forte ligado à pergunta-guia. Cada um diz o nome na primeira fala. |
| 2 · Contexto | 0:30–1:15 | Integrante 1 | 2 | Quem é o público, que decisão ele toma, por que agora. |
| 3 · Conflito | 1:15–2:00 | Integrante 2 | 3 | A tensão que os dados mostram. **Termina com a Big Idea.** |
| (opcional) Como chegamos aqui | ≤ 30 s | Integrante 2 | 4 | Fontes e o desenho do pipeline (`docs/diagrama_fluxo.png`). Sem código. |
| 4 · Evidência | 2:00–4:30 | Integrantes 3 e 4 | 5 a 8 | 3 ou 4 gráficos do painel, **um por slide**, cada um com uma mensagem e o número. |
| 5 · Recomendação | 4:30–5:45 | Integrante 5 | 9 | 1 a 3 ações: o que fazer, quem faz, que resultado esperar. |
| 6 · Limitações e fechamento | 5:45–6:30 | Integrante 5 | 10 | 1 ou 2 frases de limitação + Big Idea repetida. |

Gráficos sugeridos para os slides de evidência (já exportados em `figuras/`):
`g5_grupos_despesa.png`, `g2_distancia_gasto.png`, `g8_ranking_ufs.png`, `g6_calor_regiao_grupo.png` (ou `g3_boxplot_regioes.png`).

Lembretes da rubrica: falar para o público e não para o professor; sem jargão (em vez de "merge", "juntamos as despesas com o cadastro de cada deputado");
não ler os slides; ensaiar com cronômetro (o professor para de assistir aos 8 minutos); áudio limpo e no mínimo 720p.

## 5. Resumo executivo (1 página, `docs/resumo_executivo.pdf`)

Precisa ter, numa única página e compreensível sem o vídeo: **Big Idea**, **2 ou 3 gráficos** (versões menores dos gráficos do painel),
**recomendações** e **limitações**. Se faltar um desses itens ou passar de uma página, a nota cai para 50%.

## 6. Checklist de entrega

- [ ] Células ✍️ do notebook 03 preenchidas pelo grupo e notebooks rodados com *Restart & Run All*
- [ ] Repositório no GitHub com a estrutura do README e **commits de todos os integrantes** (exigência do enunciado)
- [ ] `docs/resumo_executivo.pdf` (1 página)
- [ ] `docs/pitch_slides.pdf` (até 10 slides, um gráfico por slide, título que diz a conclusão)
- [ ] Vídeo de 5 a 7 min no YouTube (não listado) ou no Drive ("qualquer pessoa com o link"), com o link **no README e no AVA**
- [ ] Entrega no AVA até **11/12, 19h (Turma B)**: sem prorrogação

## 7. Checkpoints no AVA

| CP | O que postar | Onde está |
|---|---|---|
| CP1 | Fontes aprovadas e primeiro merge validado (`indicator=True`) | nb 01: seção 1 (fontes) e seção 5 (merge despesas × deputados) |
| CP2 | Banco criado e pelo menos 4 consultas rodando | nb 02 + `sql/consultas.sql` (12 consultas) |
| CP3 | Perguntas, hipóteses e rascunho do painel final | nb 03: seção 1 e `figuras/painel_final.png` |
