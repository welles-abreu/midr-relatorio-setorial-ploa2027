# Painel Interativo de Dados Orçamentários do MIDR — Relatório Setorial PLOA 2027

Consolidação, auditoria e visualização interativa dos dados do **Relatório Setorial da Área Temática IV (PLN 24/2026 — PLOA 2027)** referentes ao **Ministério da Integração e do Desenvolvimento Regional (MIDR)**.

## Arquivos Principais

- **`index.html`** — Painel web interativo com duas telas:
  1. **Visão Consolidada**: filtros por RP, Unidade/Secretaria e busca textual, KPIs executivos, gráficos comparativos e matriz hierárquica expansível (`Tipo > Unidade > Ação > Subtítulo > RP`).
  2. **Análise de Irrigação (ADCT Art. 42)**: recorte na subfunção `SF = 607`, verificação dos mínimos constitucionais (50% Nordeste e 20% Centro-Oeste), gráficos regionais e matriz expansível.
- **`infografico.html`** — Infográfico visual transparente do processo ponta a ponta e da atuação de cada agente.
- **`tutorial.html`** — Vídeo tutorial narrado em português para iniciantes explicando as 2 telas do painel e o infográfico (`audio_cap1.wav` a `audio_cap4.wav`).
- **`AGENTS.md`** — Documentação completa da arquitetura multiagente, reconciliação numérica (PDF vs. Power BI) e reprodutibilidade.
- **`midr_relatorio_setorial_ploa2027_consolidado.xlsx`** — Planilha Excel contínua com todas as **537 linhas** das páginas 75 a 91 do PDF oficial (7 UOs, total `R$ 9.490.058.110`).
- **`painel_bi_dados.csv` / `dados_painel.json`** — Base do modelo Power BI (279 registros, 6 UOs, total `R$ 8.850.697.871`).
