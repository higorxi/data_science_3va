# Projeto Final · Pipeline de Dados: da limpeza à história · Grupo 8

**Data Science · Engenharia de Software · UniEVANGÉLICA · Turma B · 3ª VA**

**Integrantes:** Brunno Rafael Magalhães Silva, Fellipe Domingos Silva, Gutto de Souza Sales, Gustavo Garcia Neres, Higor Giovane Monteiro Torres, Rafael Dias Ferreira Santos

**Tema:** Transparência: gastos da Cota para o Exercício da Atividade Parlamentar (CEAP) da Câmara dos Deputados.

**Pergunta-guia:** Quem gasta mais da cota parlamentar, com quê, e a distância da UF até Brasília explica a diferença entre as regiões?

**Recorte:** todos os deputados da legislatura 57 (27 UFs), despesas com competência em 2025. 235.726 lançamentos, 562 deputados com despesa.
O trabalho de limpeza usava só o Centro-Oeste. Ampliamos para o país inteiro para poder comparar regiões, mantendo o mesmo dataset e o mesmo código de limpeza.

**🎥 Vídeo do pitch (6:37):** <https://drive.google.com/file/d/1TciT6QwfMrxg57ma8ns9eiYaO27i9Np8/view?usp=sharing>  
**Slides:** [`docs/pitch_slides.pdf`](docs/pitch_slides.pdf) · **Roteiro:** [`docs/roteiro_pitch.md`](docs/roteiro_pitch.md)

## Fontes de dados

| Fonte | Publicador | Link | Formato | Coleta |
|---|---|---|---|---|
| Despesas da CEAP por deputado (principal) | Câmara dos Deputados | <https://dadosabertos.camara.leg.br/api/v2/deputados/{id}/despesas?idLegislatura=57&ano=2025> | JSON | 04/12/2026 |
| Lista de deputados da legislatura 57 | Câmara dos Deputados | <https://dadosabertos.camara.leg.br/api/v2/deputados?idLegislatura=57&itens=1000> | JSON | 04/12/2026 |
| Cadastro individual do deputado | Câmara dos Deputados | <https://dadosabertos.camara.leg.br/api/v2/deputados/{id}> | JSON | 04/12/2026 |
| Partidos da legislatura 57 | Câmara dos Deputados | <https://dadosabertos.camara.leg.br/api/v2/partidos?idLegislatura=57&itens=100> | JSON | 04/12/2026 |
| UFs e regiões | IBGE | <https://servicodados.ibge.gov.br/api/v1/localidades/estados> | JSON | 04/12/2026 |
| Centroide e área das UFs | IBGE | <https://servicodados.ibge.gov.br/api/v3/malhas/estados/{codigo}/metadados> | JSON | 04/12/2026 |
| Cópia do trabalho de limpeza (Centro-Oeste) | Câmara dos Deputados | mesma API da fonte principal | JSON | 23/10/2026 |

Documentação da API da Câmara: <https://dadosabertos.camara.leg.br/swagger/api.html> ·
Significado dos campos da CEAP: <https://dadosabertos.camara.leg.br/howtouse/2023-12-26-dados-ceap.html>

As respostas brutas das APIs estão em `dados/brutos/` (JSON compactado com gzip).

## Estrutura

```
projeto-grupo08/
├── README.md
├── requirements.txt
├── dados/
│   ├── brutos/        # respostas das APIs (json.gz)
│   ├── tratados/      # tabelas depois da limpeza e integração (fato e dimensões)
│   └── projeto.db     # banco SQLite gerado pelo notebook 02
├── notebooks/
│   ├── 01_extracao_integracao.ipynb
│   ├── 02_etl_sql.ipynb
│   └── 03_eda_visualizacao.ipynb
├── sql/
│   └── consultas.sql
├── figuras/           # gráficos exportados em PNG (inclui painel_final.png)
└── docs/
    ├── dicionario_dados.md
    ├── diagrama_fluxo.png
    ├── guia_resumo_e_pitch.md
    ├── roteiro_pitch.md        # roteiro do vídeo, trecho por trecho
    ├── pitch_slides.pdf        # 10 slides do pitch
    ├── pitch_video.md          # link do vídeo
    └── resumo_executivo.pdf    # resumo executivo de 1 página
```

## Como rodar

```bash
python -m venv .venv
source .venv/bin/activate          # no Windows: .venv\Scripts\activate
pip install -r requirements.txt
jupyter notebook                   # ou abrir no VS Code
```

Rodar os notebooks **na ordem** 01 → 02 → 03, cada um com *Kernel → Restart & Run All*.
O notebook 01 lê os arquivos de `dados/brutos/`. Para baixar os dados de novo direto das APIs, mude `ATUALIZAR_DADOS = True` no início do notebook 01
(são cerca de 2.500 chamadas, de 5 a 15 minutos).

O banco `dados/projeto.db` tem cerca de 83 MB (abaixo do limite de 100 MB do GitHub). Se preferirem não subir o arquivo, o notebook 02 recria o banco a partir de `dados/tratados/`.

## Principais decisões de tratamento

- **Valor líquido recalculado:** na coleta de 04/12/2026 a API trouxe `valorLiquido` com sinal invertido na maioria dos registros.
  Usamos `valor_documento − valor_glosa`, validado contra a coleta de outubro (notebook 01, seção 3.1).
- **Gasto por deputado-mês:** como suplentes e quem deixou o cargo têm poucos meses de despesa, as comparações usam gasto médio mensal.
- **Nenhum registro removido:** duplicidades, ausentes e outliers foram contados e documentados, mas mantidos.
