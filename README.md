# finan-as
Site teste de finanças 

## Finanças
Aplicativo estático, responsivo, com login por senha única, lançamentos, contas recorrentes, pizza e previsão de 12 meses. Dados exclusivamente no Supabase.

### Configuração
1. Crie um projeto Supabase dedicado e execute `supabase/schema.sql` no SQL Editor.
2. Crie uma conta em Authentication > Users, com email dedicado e senha forte. Desabilite cadastros públicos. Autorize o UUID da conta com `insert into public.finance_access(user_id) values ('UUID');`.
3. Preencha `site/config.js` com URL do projeto, chave publishable e email dedicado (será público). Nunca use service_role, senha ou segredo no GitHub.
4. Em Settings > Pages > Source, escolha GitHub Actions. O workflow publica site/. Alternativamente, conecte o repositório ao Cloudflare Pages, sem build, diretório site.
5. Teste login válido, inválido e bloqueio do acesso anônimo antes de cadastrar dados reais.

Contas recorrentes aparecem como previsões e podem ser registradas manualmente. Calendar e WhatsApp abrem links com confirmação; não há envio automático. Não há integração bancária. O saldo é do mês, não saldo bancário acumulado. Sessão em memória, sem persistir credenciais. 

## Pessoas e filtros

Cadastro inicial de duas pessoas, com identificadores estáveis e arquivamento sem apagar lançamentos. Configurações centralizam pessoas, salários, preferências do painel e categorias personalizadas. Os filtros de pessoas, valor, categoria, status e pagamento afetam o resumo, gráficos, lançamentos e previsão; orçamento e metas continuam gerais. A opção Casa representa gastos compartilhados e não é uma pessoa. Arquivar suspende previsões salariais a partir do próximo mês, mas preserva parcelas e recorrências para revisão. Os filtros também se aplicam ao CSV mensal e ao resumo compartilhado.

## Calendário, fluxo diário e divisão (v4)

- Calendário do mês selecionado, com receitas/despesas, vencimentos, registro e edição por dia. Respeita os filtros globais.
- Previsão diária dos responsáveis selecionados, com saldos de abertura mensais por responsável. Valores ausentes são assumidos como zero somente para simulação. O saldo é de fim de dia, baseado em datas de lançamento/vencimento, não em extrato bancário.
- Gastos adicionais estimados pela média diária dos até três meses completos anteriores com registros realizados, excluindo fixas, recorrências e parcelas. Os gastos variáveis já cadastrados são deduzidos da estimativa do mês; o restante é distribuído nos dias futuros. Pendências registradas anteriores são trazidas para hoje no mês corrente. Sem histórico, a projeção contém somente compromissos cadastrados.
- Divisão opcional (desativada por padrão), das despesas de Casa: partes iguais, proporcional a salários, ou pesos personalizados. As cotas reconciliam os centavos e separam pago/pendente. É um rateio informativo recalculado conforme cadastro e configuração, não um controle de reembolsos, e não duplica lançamentos. As preferências e saldos iniciais usam finance_settings.view_preferences, já protegido por RLS.
