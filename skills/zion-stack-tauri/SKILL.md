---
name: zion-stack-tauri
description: Padrões Zion para apps desktop Tauri — backend Rust, frontend web e fronteira de comandos. Usar com zion-stack-rust, a skill do frontend escolhido e zion-coding-standards.
---

# Tauri (desktop)

- Backend segue `zion-stack-rust`; frontend segue a skill da stack web usada (React, SvelteKit ou Nuxt).
- Comandos `#[tauri::command]` são a fronteira: validam entrada, chamam services em `src-tauri/src/modules/<domain>` e devolvem DTOs serializáveis.
- Capabilities e permissões mínimas no `tauri.conf`/capabilities; nada de acesso amplo ao sistema de arquivos ou shell sem pedido.
- Erros do backend mapeados para o contrato `{ code, message }` antes de chegar ao frontend.
- Segredos nunca embutidos no bundle; use o keychain do sistema quando precisar guardar credencial.
- Atualizações automáticas só com assinatura verificada.
