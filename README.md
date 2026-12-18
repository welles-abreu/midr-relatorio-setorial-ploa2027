# Processo Legislativo Orçamentário 2027 — Dados Orçamentários do MIDR

Consolidação, auditoria e visualização interativa dos dados do **Relatório Setorial** e do **Relatório Final Consolidado (Relatoria Geral)** da **LOA/PLOA 2027 (PLN 24/2026)** referentes ao **Ministério da Integração e do Desenvolvimento Regional (MIDR)**.

## Arquivos Principais

- **`index.html`** — Painel web interativo (**Processo Legislativo Orçamentário 2027 — MIDR**) com quatro telas:
  1. **Relatório Setorial**: base Power BI auditada (279 registros, 6 UOs, total `R$ 8.850.697.871`), filtros por RP, Unidade/Secretaria e busca textual, KPIs executivos, gráficos comparativos e matriz hierárquica expansível.
  2. **Relatório Geral**: extração do Relatório Final Consolidado no mesmo recorte de 6 UOs do Relatório Setorial (293 registros agregados, sem `53210 - ANA`, total `R$ 12.203.969.026`), aplicando as mesmas regras visuais e analíticas.
  3. **Irrigação Setorial**: recorte na subfunção `SF = 607` do Relatório Setorial (`R$ 101.524.745`), verificação dos mínimos constitucionais (ADCT Art. 42: 50% Nordeste e 20% Centro-Oeste), gráficos regionais e matriz expansível.
  4. **Irrigação Geral**: recorte na subfunção `SF = 607` do Relatório Geral (`R$ 95.963.833`), verificação dos mínimos constitucionais (ADCT Art. 42), gráficos regionais e matriz expansível.
- **`infografico.html`** — Infográfico visual transparente do processo ponta a ponta e da atuação de cada agente.
- **`tutorial.html`** — Vídeo tutorial narrado em português para iniciantes explicando as 2 telas do painel e o infográfico (`audio_cap1.wav` a `audio_cap4.wav`).
- **`AGENTS.md`** — Documentação completa da arquitetura multiagente, reconciliação numérica (PDF vs. Power BI) e reprodutibilidade.
- **`midr_relatorio_setorial_ploa2027_consolidado.xlsx`** — Planilha Excel contínua com todas as **537 linhas** das páginas 75 a 91 do PDF oficial (7 UOs, total `R$ 9.490.058.110`).
- **`painel_bi_dados.csv` / `dados_painel.json`** — Base do modelo Power BI (279 registros, 6 UOs, total `R$ 8.850.697.871`).
