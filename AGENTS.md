# AGENTS.md — Arquitetura Multiagente, Governança e Transparência (Dados Orçamentários do MIDR · PLOA 2027)

Documentação técnica e de governança do projeto **Relatório Setorial PLOA 2027 (PLN 24/2026) — Ministério da Integração e do Desenvolvimento Regional (MIDR)**.

Este documento registra com total transparência o objetivo do projeto, a divisão de responsabilidades entre os agentes de IA envolvidos, as entradas e saídas de cada etapa, a auditoria cruzada entre o documento oficial do Congresso Nacional e a base do Power BI, a estrutura do repositório e os procedimentos para reprodução e atualização dos dados.

---

## 1. Contexto e Objetivo do Projeto

O projeto tem como finalidade consolidar, auditar e disponibilizar de forma interativa e transparente os dados orçamentários do **Relatório Setorial do MIDR no Projeto de Lei Orçamentária Anual de 2027 (PLOA 2027 — PLN 24/2026)**.

### Objetivos específicos

1. **Extração e Consolidação Oficial (PDF → Excel Contínuo)**:
   - Extrair integralmente os quadros orçamentários do MIDR constantes das **páginas 75 a 91 do PDF oficial do Congresso Nacional**.
   - Estruturar os dados em base tabular contínua (537 registros detalhados em nível de funcional-programática, ESF, GND, RP, MA, IDU e FTE, abrangendo as 7 Unidades Orçamentárias do órgão) e gerar planilha Excel auditável com fórmulas nativas (`Rel. Setorial (E) = Proposta (A) + Ajustes Parpré (B) + Acréscimos (C) + Cancelamentos (D)`).
2. **Auditoria Cruzada com a Base do Power BI**:
   - Confrontar a consolidação integral do PDF oficial (`537 linhas`, `7 UOs`) com a extração agregada utilizada no painel de Business Intelligence (`painel_bi_dados.csv`, `279 registros`, `6 UOs`).
   - Documentar de forma explícita a divergência de escopo referente à **UO 53210 — Agência Nacional de Águas e Saneamento Básico (ANA)**, que integra o Relatório Setorial oficial do MIDR no PDF do Congresso Nacional (58 linhas, totalizando **R$ 639.360.239** no Relatório Setorial), mas não consta na base exportada do Power BI.
3. **Visualização Interativa e Transparência**:
   - Construir um **Painel HTML Interativo com 2 telas** (`index.html`) para exploração executiva, matriz drill-down e auditoria do mínimo constitucional de Irrigação (ADCT, art. 42).
   - Construir um **Infográfico de Processo e Transparência** (`infografico.html`) apresentando a metodologia, os números consolidados e o fluxo multiagente.
   - Publicar os entregáveis em repositório no **GitHub** (GitHub Pages / código aberto).

---

## 2. Reconciliação Numérica e Nota de Auditoria (PDF Oficial vs. Power BI)

A auditoria cruzada entre o arquivo consolidado do PDF (`midr_dados.tsv` / `midr_relatorio_setorial_ploa2027_consolidado.xlsx`) e a base exportada do Power BI (`painel_bi_dados.csv`) comprovou **aderência exata ao real (R$ 0,00 de diferença)** para as 6 Unidades Orçamentárias em comum:

| Escopo da Base | Registros | Proposta (A) | Ajustes Parpré (B) | Acréscimos (C) | Cancelamentos (D) | Rel. Setorial (E) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| **PDF Oficial — 6 UOs (sem ANA)** | 479 | R$ 6.473.443.670 | -R$ 46.038.544 | R$ 2.423.492.745 | -R$ 200.000 | **R$ 8.850.697.871** |
| **Power BI (`painel_bi_dados.csv`)** | 279 | R$ 6.473.443.670 | -R$ 46.038.544 | R$ 2.423.492.745 | -R$ 200.000 | **R$ 8.850.697.871** |
| **Diferença (6 UOs comuns)** | — | R$ 0 | R$ 0 | R$ 0 | R$ 0 | **R$ 0** |
| **UO 53210 — ANA (somente PDF)** | 58 | R$ 638.397.864 | -R$ 237.625 | R$ 1.200.000 | R$ 0 | **R$ 639.360.239** |
| **Total Geral MIDR (PDF — 7 UOs)** | **537** | **R$ 7.111.841.534** | **-R$ 46.276.169** | **R$ 2.424.692.745** | **-R$ 200.000** | **R$ 9.490.058.110** |

> **Observação de Auditoria — UO 53210 (ANA):**
> O Relatório Setorial do MIDR (PLN 24/2026, págs. 75–91) contempla **7 Unidades Orçamentárias**: `53101` (MIDR Administração Direta — 198 linhas), `53201` (CODEVASF — 147 linhas), `53202` (SUDAM — 28 linhas), `53203` (SUDENE — 23 linhas), `53204` (DNOCS — 54 linhas), `53207` (SUDECO — 29 linhas) e `53210` (ANA — 58 linhas). A base `painel_bi_dados.csv` consolida os dados em nível de ação/subtítulo/RP/ESF (`279` registros) apenas para as 6 primeiras UOs, razão pela qual os indicadores derivados exclusivamente do Power BI somam **R$ 8.850.697.871**, enquanto o total setorial completo no documento oficial do Congresso Nacional é de **R$ 9.490.058.110**. Ambas as visões são preservadas e explicitadas no painel para garantir rastreabilidade integral.

---

## 3. Arquitetura Multiagente e Fluxo de Colaboração

O projeto foi executado sob um modelo de **orquestração multiagente especializada**, no qual cada agente atuou com escopo delimitado, entradas verificáveis e entregas auditáveis antes da integração final.

```mermaid
flowchart TD
    PDF["PDF Oficial PLOA 2027 (Pags. 75-91)"] --> ORC["Orquestrador Principal (Antigravity / Gemini)"]
    PBI["painel_bi_dados.csv (279 registros Power BI)"] --> ANA["midr-data-analyst (Analista de Dados Orcamentarios)"]
    ORC -->|"midr_dados.tsv + build_excel.ps1"| XLSX["midr_relatorio_setorial_ploa2027_consolidado.xlsx (537 linhas, 7 UOs)"]
    ORC -->|"Auditoria cruzada UO 53210 (ANA)"| ANA
    ANA -->|"dados_painel.json (KPIs, rankings, ADCT art. 42)"| UX["ux-ui-architect (Arquiteto de UX/UI)"]
    UX -->|"Especificacao visual e matriz drill-down (2 telas)"| ORC
    ORC -->|"Integracao HTML/CSS/JS"| APP["index.html e infografico.html"]
    DOC["process-documenter (Documentador de Processos)"] -->|"AGENTS.md + estrutura do infografico"| APP
    DOC -->|"AGENTS.md"| REPO["Repositorio GitHub"]
    APP --> VER["browser / browser-verifier (Verificador de Interface)"]
    VER -->|"Validacao visual e funcional aprovada"| ORC
    ORC -->|"Commit e publicacao final"| REPO
```

### Detalhamento dos Agentes

| Agente | Papel / Especialidade | Entradas (Inputs) | Responsabilidades Principais | Saídas (Outputs) |
| --- | --- | --- | --- | --- |
| **Orquestrador Principal** *(Antigravity / Gemini)* | Coordenação geral, engenharia de dados e integração | PDF oficial do Congresso Nacional (PLN 24/2026, págs. 75–91); entregas dos subagentes | Extração integral dos dados do PDF para formato tabular (`midr_dados.tsv`); geração do Excel contínuo via `build_excel.ps1`; verificação matemática linha a linha (`A+B+C+D=E`); despacho e coordenação dos subagentes; integração final do código (`index.html`, `infografico.html`) e publicação no GitHub. | `midr_dados.tsv`, `build_excel.ps1`, `midr_relatorio_setorial_ploa2027_consolidado.xlsx`, código integrado e repositório publicado no GitHub. |
| **`midr-data-analyst`** *(Analista de Dados Orçamentários)* | Análise fiscal, estatística e auditoria constitucional | `painel_bi_dados.csv` (279 registros agregados); totais consolidados das 7 UOs (incluindo observação da UO 53210 - ANA) | Processamento e validação dos 279 registros do Power BI; cálculo de KPIs, participação por UO/Programa/RP e rankings de acréscimos e emendas; auditoria do cumprimento do mínimo constitucional de Irrigação (ADCT, art. 42) nas segmentações `Nordeste`, `Centro-Oeste` e `Nacional`; estruturação analítica para o painel. | `dados_painel.json` (KPIs, séries analíticas, tabelas drill-down e métricas de auditoria). |
| **`ux-ui-architect`** *(Arquiteto de UX/UI)* | Design de informação, usabilidade e arquitetura de interface | `dados_painel.json` e requisitos de negócio (painel de 2 telas + infográfico) | Definição do sistema visual (paleta institucional, tipografia, cartões KPI e badges de status), hierarquia de informação das 2 telas do painel interativo, especificação da matriz drill-down responsiva (UO → Programa → Ação/Subtítulo) e recomendações de microinterações e acessibilidade. | Especificação técnica e visual de UX/UI para `index.html` (2 telas) e diretrizes de layout para o projeto. |
| **`process-documenter`** *(Documentador de Processos e Transparência)* | Governança, rastreabilidade e comunicação técnica | Metadados do pipeline, arquivos gerados no workspace, métricas auditadas e escopo dos agentes | Redação deste arquivo `AGENTS.md` com documentação fiel de objetivos, agentes, arquitetura de arquivos e reprodutibilidade; estruturação narrativa e informacional do infográfico de transparência (`infografico.html`) para leigos e gestores públicos. | `AGENTS.md` e estrutura editorial/conceitual do `infografico.html`. |
| **`browser` / `browser-verifier`** *(Verificador de Interface)* | Garantia de qualidade (QA) visual e funcional em navegador real | Arquivos `index.html` e `infografico.html` integrados | Execução e inspeção em navegador real; validação da alternância entre as 2 telas do painel, funcionamento dos filtros e matriz drill-down, checagem de layout responsivo (desktop/mobile), verificação de renderização de gráficos/ícones e ausência de erros de console ou quebra visual. | Relatório de validação visual/funcional e evidências de conformidade antes da publicação. |

### Dinâmica de Colaboração

1. **Ingestão e Linha de Base Auditada**: O *Orquestrador Principal* extraiu e validou os dados primários do PDF oficial, estabelecendo a referência matemática absoluta de 537 linhas / 7 UOs.
2. **Análise Paralela Especializada**: De posse do CSV exportado do Power BI e do alerta de auditoria sobre a UO 53210 (ANA), o agente `midr-data-analyst` gerou os indicadores consolidados (`dados_painel.json`) e apurou a aderência ao art. 42 do ADCT (Irrigação).
3. **Arquitetura Visual e Documentação**: Em sequência/paralelo, o `ux-ui-architect` desenhou a experiência das 2 telas e da matriz drill-down, enquanto o `process-documenter` estruturou a governança (`AGENTS.md`) e o roteiro transparente de `infografico.html`.
4. **Integração e Verificação em Browser**: O *Orquestrador Principal* consolidou o front-end estático, submetendo `index.html` e `infografico.html` ao agente `browser` (`browser-verifier`) para validação em navegador real antes do push final para o GitHub.

---

## 4. Arquitetura dos Arquivos no Repositório

| Arquivo | Papel no Repositório | Origem / Responsável |
| --- | --- | --- |
| `index.html` | Aplicação web principal (**Painel HTML Interativo com 2 telas**): visão executiva com KPIs, rankings, análise de emendas/acréscimos, auditoria constitucional de Irrigação (ADCT art. 42), nota de transparência sobre a UO 53210 (ANA) e matriz drill-down responsiva. | Orquestrador Principal + `ux-ui-architect` + `midr-data-analyst` |
| `infografico.html` | Página estática de **Infográfico de Transparência**: síntese visual do Relatório Setorial PLOA 2027 (MIDR), reconciliação de dados e explicação didática da arquitetura multiagente utilizada. | Orquestrador Principal + `process-documenter` |
| `AGENTS.md` | Documento de governança, transparência do fluxo multiagente, auditoria cruzada e guia de reprodutibilidade. | `process-documenter` |
| `painel_bi_dados.csv` | Base agregada exportada do Power BI contendo **279 registros** (6 UOs, sem a UO 53210 - ANA), utilizada como insumo analítico pelo `midr-data-analyst` (`SumRel__Setorial__E_ = R$ 8.850.697.871`). | Base de origem Power BI |
| `midr_relatorio_setorial_ploa2027_consolidado.xlsx` | Planilha Excel consolidada e auditável com **537 linhas de dados** (cabeçalho congelado na linha 1, autofiltro `A1:R538`, 7 UOs, totalizando `R$ 9.490.058.110` na coluna `Rel. Setorial (E)` com fórmula dinâmica `=N+O+P+Q`). | Orquestrador Principal (`build_excel.ps1`) |
| `midr_dados.tsv` | Base tabular intermediária em UTF-8 delimitada por tabulação (`537` linhas de dados + cabeçalho), extraída das páginas 75 a 91 do PDF oficial do Congresso Nacional. | Orquestrador Principal |
| `build_excel.ps1` | Script PowerShell gerador do arquivo `.xlsx` em formato OpenXML nativo a partir de `midr_dados.tsv`, garantindo reprodutibilidade determinística sem necessidade de Microsoft Excel instalado. | Orquestrador Principal |
| `dados_painel.json` *(artefato de dados)* | Estrutura JSON intermediária com KPIs, rankings, agregações e métricas de auditoria (ADCT art. 42) consumida ou embutida no `index.html`. | `midr-data-analyst` |

---

## 5. Como Reproduzir e Atualizar os Dados

### 5.1. Regeneração do Excel Consolidado (`.xlsx`)

O arquivo `midr_relatorio_setorial_ploa2027_consolidado.xlsx` pode ser reconstruído integralmente a partir de `midr_dados.tsv` em ambiente Windows (PowerShell 5.1+ ou PowerShell 7+) sem dependências externas:

```powershell
powershell -ExecutionPolicy Bypass -File ".\build_excel.ps1"
```

Também é possível informar caminhos customizados pelos parâmetros `-InputTsv` e `-OutputXlsx`:

```powershell
powershell -ExecutionPolicy Bypass -File ".\build_excel.ps1" `
  -InputTsv ".\midr_dados.tsv" `
  -OutputXlsx ".\midr_relatorio_setorial_ploa2027_consolidado.xlsx"
```

O script cria a planilha `MIDR_Consolidado` com:
- 18 colunas padronizadas (`A` a `R`), cabeçalho congelado (`A2`) e autofiltro (`A1:R538`);
- Tipagem numérica explícita para classificadores (`GND`, `RP`, `MA`, `IDU`, `FTE`) e valores orçamentários (`Proposta (A)`, `Ajustes Parpré (B)`, `Acréscimos (C)`, `Cancelamentos (D)`);
- Fórmula explícita `N{linha}+O{linha}+P{linha}+Q{linha}` acompanhada do valor em cache na coluna `R` (`Rel. Setorial (E)`).

### 5.2. Fluxo de Atualização (ex.: Substitutivo, Parecer Final ou LOA)

Para atualizar o projeto diante de novas versões orçamentárias (ex.: Redação Final ou Autógrafo da LOA 2027):

1. **Atualização da Base Oficial**: Atualizar `midr_dados.tsv` mantendo exatamente as 18 colunas do esquema (`UO_Codigo` até `Rel_Setorial`) e executar `build_excel.ps1`.
2. **Validação Matemática Obrigatória**: Confirmar que, em 100% das linhas, `Proposta + Ajustes_Parpre + Acrescimos + Cancelamentos == Rel_Setorial` e conferir o fechamento por UO.
3. **Atualização do CSV do Power BI**: Substituir `painel_bi_dados.csv` pela nova extração do BI e verificar se a **UO 53210 (ANA)** passou a constar na extração ou permanece segregada, atualizando a nota de auditoria caso haja mudança de escopo.
4. **Reprocessamento Analítico e Interface**: Reexecutar a geração de `dados_painel.json` (pipeline `midr-data-analyst`), atualizar o conteúdo embarcado/referenciado em `index.html` e `infografico.html` e validar em navegador (`browser-verifier`) antes de publicar no GitHub.
