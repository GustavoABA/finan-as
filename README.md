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
