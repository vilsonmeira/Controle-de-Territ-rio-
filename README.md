# Território em Campo

Controle de territórios/mapas do serviço de campo das Testemunhas de Jeová, com login e sincronização entre dirigentes.

## Recursos
- 35 territórios cadastrados com foto do cartão (S-12-T), ruas principais e status
- Dirigentes de campo: ancião, servo ministerial, publicador ou pioneiro
- Controle de saída e retorno dos mapas, com histórico e alertas
- Foto do mapa pela câmera ou pasta, guardada em storage privado
- Busca de mapas no Google Drive, Gmail, Hotmail/Outlook e OneDrive
- Compartilhamento pelo WhatsApp, individual ou em grupo
- Backup exportável em JSON

## Backend (Supabase)
Projeto Supabase: `zeejleodbzmtvtowwhaq` (mesmo projeto, tabelas separadas `territorio_*`).
Estrutura em `supabase/migration.sql`: membros, dirigentes, mapas, movimentações,
RLS (só membros ativos acessam) e bucket privado `territorio-mapas`.

## Publicação
Site estático: publique o `index.html` (ex.: Vercel importando este repositório).
