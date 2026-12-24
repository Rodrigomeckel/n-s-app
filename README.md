# Entre Nós — como colocar no ar

1. **Segurança:** gere uma NOVA secret key no Supabase (Settings > API Keys) — a antiga foi exposta. O app usa apenas a publishable key.
2. **Banco:** Supabase > SQL Editor > cole `supabase/schema.sql` > Run.
3. **Cadastro (a função é opcional; sem ela o app usa o cadastro normal com "Confirm email" desligado):** Supabase > Edge Functions > Deploy a new function > nome `signup` > cole o conteúdo de `supabase/functions/signup/index.ts` > Deploy. Depois, nas configurações da função, DESLIGUE "Verify JWT" / "Enforce JWT verification". Em Authentication > Providers > Email deixe o provedor ligado e "Confirm email" desligado.
4. **Realtime:** o SQL já ativa; confira em Database > Replication se necessário.
5. **Hospedagem (HTTPS obrigatório):** suba todos os arquivos desta pasta (exceto `supabase/`) no Netlify, Vercel ou GitHub Pages.
6. Authentication > URL Configuration: coloque a URL do site em "Site URL".
7. Crie as duas contas: a primeira escolhe "Criar espaço" e a segunda usa o código de convite (aparece em Nós / Mais).
8. iPhone: Safari > Compartilhar > Adicionar à Tela de Início.

## Estrutura
- `index.html` — o app (já aponta para o seu projeto Supabase e chama a função `signup`)
- `manifest.json`, `sw.js`, `icon-*.png`, `apple-touch-icon.png` — PWA
- `supabase/schema.sql` — banco, RLS, storage, tempo real
- `supabase/functions/signup/index.ts` — cadastro sem e-mail
- `supabase/config.toml` — deixa a função sem verificação de JWT (deploy via CLI)

## Aba "Ela 🌸" (saúde feminina) — v2
1. Supabase > SQL Editor: rode, nesta ordem, `supabase/migrations/002_ela.sql` depois `supabase/migrations/003_ela_v2.sql` e por fim `supabase/migrations/004_ela_calendario.sql` (todos podem ser rodados mais de uma vez; nada é apagado).
2. Troque `index.html` e `sw.js` na hospedagem.
3. A aba tem 5 seções: 01 Visão geral · 02 Saúde menstrual (Ciclos, Calendário, Ausência) · 03 Diário e bem-estar · 04 Conhecimento e autocuidado · 05 Compartilhamento.
4. Previsões só aparecem com histórico real suficiente e regular; nunca se usa ciclo padrão de 28 dias. Ausência prolongada (cerca de 3 meses ou mais) gera aviso informativo, sem diagnóstico.
5. Compartilhamento: ela escolhe cada permissão (todas desligadas por padrão), convida, ele aceita, ela confirma. Ele só recebe o que ela autorizou, só de hoje, pela função `cycle_partner_view`; não lê nenhuma tabela. Pode revogar a qualquer momento.

## Aba Ela · evolução 3.0
- Rode `supabase/migrations/004_ela_v3.sql` no Supabase (depois da 002 e da 003). Sem ela, o app continua funcionando e mostra um aviso nos recursos que dependem dela.
- Novos recursos (todos privados, nunca compartilhados com o companheiro): intensidade de cólicas e estresse no diário, **Padrões** ("Conheça melhor seu corpo"), **Corpo** (mapa corporal), **Meu momento**, **Minha consulta** (dúvidas, histórico e resumo em PDF), lembretes personalizados, biblioteca por categorias com recomendações e **Minha jornada**.
- `cycle_partner_view`, convites, permissões e revogação não foram alterados.

## Calendário: todos os meses e "Ausente"
- Para o companheiro ver também os meses antigos, rode `supabase/migrations/006_ela_calendario_completo.sql` (antes o banco enviava só as 8 últimas menstruações).
- **Ausente** (cinza): depois de 35 dias sem nova menstruação registrada (até 45, se os ciclos costumam ser mais longos), o calendário mostra o ciclo típico e marca como Ausente a partir da data em que a próxima era esperada. Intervalos antigos com mais de 60 dias seguem a mesma regra. Com menos de 3 menstruações registradas, não há ciclo típico: Ausente começa no 36º dia.

## Tema claro / escuro
Botão redondo (lua/sol) no canto inferior direito, acima da barra de navegação. A escolha fica salva no aparelho (`localStorage.entheme`); o padrão é o tema claro. O tema escuro usa tons de ameixa e rosa suave, e as cores vêm de variáveis CSS e de regras `html[data-theme=dark]` ao fim do CSS.

## Fases do ciclo, calendário e registro de menstruação
- As fases (menstrual, folicular, ovulatória e lútea) são estimadas a partir de 3 menstruações registradas (2 intervalos), com nível de confiança baixo, moderado ou alto conforme a quantidade e a regularidade dos intervalos. Ciclos passados são coloridos com o comprimento real de cada ciclo; os próximos, com a média dos até 6 últimos intervalos.
- Regras únicas (`cycleDays` em `index.html`): ovulação = próxima menstruação − 14; janela fértil = os 5 dias anteriores e o dia da ovulação; folicular = do 1º dia da menstruação até a véspera da ovulação; lútea = do dia seguinte até a véspera da próxima menstruação.
- O calendário pinta como prevista só a duração estimada da menstruação; a margem de variação aparece no texto (e no calendário apenas quando o ciclo atual está atrasado).
- O calendário diferencia registrado (cor cheia), calculado (cor suave) e previsto (tracejado). Tocar em um dia mostra a fase, o dia do ciclo e a explicação.
- "Finalizar menstruação" aparece na tela inicial, no calendário, em Ciclo e no histórico quando há uma menstruação em andamento. O formulário evita datas no futuro, término antes do início e registros duplicados ou sobrepostos.
