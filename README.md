# Torneios de Vôlei de Areia

Sistema real (Cloudflare Workers + Supabase): chaveamento, placar ao vivo, fila de quadras,
inscrição pública de times (pendente), painel do organizador e Admin Licenças.

- Front público: torneios, categorias, jogos, campeão e inscrição de time.
  Consultas públicas **não** selecionam `whatsapp` nem `pago`.
- Painel: login Supabase Auth (sem cadastro público). Após logar, tela de ativação com
  **somente o campo da chave**. Admin Licenças (dentro do painel) gera chaves
  7/30/90/180/365 dias ou vitalícia, com limite de dispositivos simultâneos;
  a mesma chave pode ser editada para mais dias/dispositivos, revogada e ter
  dispositivos removidos. Validade começa na primeira ativação.
- Formatos: eliminatória simples, grupos + eliminatória (básico), todos contra todos
  e dupla eliminatória (geração básica de chave vencedores + repescagem).
- Base real começa vazia, sem dados demo no banco.

## Limite honesto da licença

A conferência da chave é feita no front contra a tabela `licencas` (RLS exige usuário
logado) com `device_id` guardado no navegador e carência offline pelo vencimento salvo.
**Não é token assinado** como na versão dentro do Muse: quem tiver login de organizador
consegue ler as chaves. Para venda a terceiros, o passo seguinte é validar no servidor
(Edge Function/Worker) com assinatura. Primeira execução: se ainda não existe nenhuma
licença, o dono entra para gerar a primeira chave em Admin Licenças.

## Deploy

GitHub Actions + wrangler (`.github/workflows/deploy.yml`, secrets
`CLOUDFLARE_API_TOKEN`/`CLOUDFLARE_ACCOUNT_ID`) ou conectar o repositório na Cloudflare
com deploy command `npx wrangler deploy`. Não usar os dois ao mesmo tempo.

## Paridade com o sistema original (2026-12-28)
Versão portada igual ao painel original: login fotográfico, Início, Torneios, Categorias completas, Inscrições, Sorteio com prévia, Chaveamento/placar ponto a ponto, Classificação/pódio, Financeiro, Configurações/usuários, Mercado Pago só superadmin (pré-integrado, sem credencial secreta no front) e Admin Licenças com ativação de um campo só.
Antes de usar, rodar `migracao-paridade.sql` no SQL Editor do Supabase.
Licença: conferência na tabela do Supabase + aparelho; sem servidor próprio não há token assinado — para vender a terceiros, validar no servidor depois.


## PWAs independentes por link
- `/` Painel Torneios (manifest-painel.webmanifest)
- `/admin` Admin Licenças (manifest-admin.webmanifest)
- `/pontuador` Pontuador (manifest-pontuador.webmanifest)
Cada um com id, nome, start_url/scope, ícone e cache próprios; instala separado no aparelho. Ícones PNG servidos pelo worker.js (base64), padrão Enzzo.
