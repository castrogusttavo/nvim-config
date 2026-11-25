# Atalhos do Neovim

**Leader = Espaço.** Aperte Espaço e espere para o which-key mostrar o menu. Para buscar um atalho
pelo nome, use `;k`.

## Núcleo

| Teclas | Ação |
|---|---|
| `x` | Apaga o caractere sem copiar |
| `<leader>d` / `<leader>c` | Apagar / alterar sem copiar (normal e visual) |
| `<leader>p` (visual) | Cola sem perder o que está copiado |
| `dw` | Apaga a palavra **anterior** sem copiar |
| `+` / `-` | Incrementa / decrementa número |
| `Ctrl+a` | Seleciona tudo |
| `<leader>o` / `<leader>O` | Nova linha abaixo / acima, sem continuar comentário |
| `Alt+o` | Avança na jump list (`Ctrl+o` volta) |
| `ZR` | Reinicia o Neovim (salve antes com `:wa`) |

## Abas, janelas e buffers

| Teclas | Ação |
|---|---|
| `te` / `tc` | Nova aba / fecha a aba |
| `Tab` / `Shift+Tab` | Próxima / anterior aba |
| `ss` | Divide e abre **abaixo** |
| `sv` | Divide e abre **do lado** |
| `sh` `sj` `sk` `sl` | Move o foco entre janelas (esquerda, baixo, cima, direita) |
| `\\` | Lista buffers |
| `<leader>bd` | Fecha buffers ocultos |

## Buscar e navegar

| Teclas | Ação |
|---|---|
| `;f` | Buscar arquivos |
| `;r` | Buscar texto no projeto |
| `;;` | Reabrir o último picker |
| `;e` | Diagnósticos |
| `;n` | Histórico de notificações |
| `;k` | Buscar atalhos (keymaps) |
| `;h` | Hunks do git |
| `]]` / `[[` | Próxima / anterior ocorrência da palavra sob o cursor |
| `sf` | Explorador (oil): `h` sobe, `Enter` abre, `q` fecha |

## Código (LSP)

| Teclas | Ação |
|---|---|
| `gd` / `gD` | Definição / declaração |
| `gy` | Definição do tipo |
| `gr` | Referências |
| `gI` | Definição real (pula `.d.ts`) ou implementação |
| `;c` | Chamadas de entrada |
| `K` | Documentação |
| `gK` ou `Ctrl+k` (insert) | Ajuda de assinatura |
| `Ctrl+j` | Próximo diagnóstico |
| `<leader>ca` | Code actions |
| `<leader>cr` / `<leader>cR` | Renomear símbolo / renomear arquivo |
| `<leader>f` | Formatar (também formata ao salvar) |
| `<leader>cl` | Info do LSP |

## Git

| Teclas | Ação |
|---|---|
| `;g` | Lazygit (`e` abre o arquivo na janela de origem) |
| `<leader>gb` / `<leader>gB` | Blame da linha / do buffer |
| `<leader>go` | Abre o arquivo como estava no commit da linha |
| `<leader>gh` | Stage / unstage do hunk |
| `<leader>gs` | Stage / unstage do buffer |
| `<leader>gd` | Liga/desliga o overlay do diff |
| `]c` / `[c` | Próximo / anterior hunk |
| `<leader>dv` | CodeDiff |
| `<leader>dh` / `<leader>dH` | Histórico do arquivo / do repositório |

## Claude Code e utilidades

| Teclas | Ação |
|---|---|
| `<leader>as` (visual) | Envia a seleção para o Claude |
| `<leader>as` (no oil) | Adiciona o arquivo sob o cursor |
| `<leader>ab` | Adiciona o buffer atual ao contexto |
| `<leader>aa` / `<leader>ad` | Aceita / recusa o diff (`:w` aceita, `:q` recusa) |
| `<leader>ai` | Status da conexão |
| `<leader>yf` / `<leader>yp` | Copia o caminho com `#L<linha>` (relativo / absoluto) |
| `<leader>cc` (visual) | Copia a seleção como bloco de código Markdown |
| `<leader>j` | Abre o `package.json` do projeto |
| `<leader>ut` | Escolher o tema |

Para conectar o Claude: abra o Neovim no projeto e, numa **outra aba do terminal**, na mesma pasta, rode
`claude --ide` (ou `/ide` numa sessão aberta). Com **mais de um Neovim aberto no mesmo projeto**, o
`--ide` não escolhe sozinho: use `/ide` e selecione o certo, ou feche o que sobrar. Se não conectar,
`:checkhealth claudecode`.

## Completion e comandos

| Teclas | Ação |
|---|---|
| `Enter` | Aceita a sugestão do completion |
| `Ctrl+y` | Aceita e confirma |
| `:Theme` | Escolhe o tema |
| `:TsServer [vtsls\|tsgo]` | Alterna o servidor de TypeScript |
| `:ToggleFormatter` | Liga/desliga a formatação ao salvar |
| `:GitLink` | Copia a URL do GitHub da linha |
| `:Mason` | Gerencia servidores e formatadores |
