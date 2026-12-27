# nvim-config

Minha configuração do Neovim para *agentic coding*: LSP nativo, picker, git e o Claude Code
rodando num terminal separado, conectado ao editor.

Baseada no artigo **[Effective Neovim setup for agentic coding, towards 2027](https://www.devas.life/effective-neovim-setup-for-agentic-coding-towards-2027/)**
de Takuya Matsuyama (craftzdog). O código original dele está em
[craftzdog/dotfiles](https://github.com/craftzdog/dotfiles); esta versão foi adaptada (namespace
`castro`, shell zsh, outras linguagens, Claude Code no lugar do Copilot).

## Requisitos

| O quê | Para quê |
|---|---|
| **Neovim 0.12 ou mais novo** | `vim.pack`, `vim.lsp.enable` e ui2 são embutidos a partir da 0.12 |
| `git`, `curl`, `tar` | `vim.pack` clona os plugins; o blink.cmp baixa o binário |
| `tree-sitter` (CLI) e um compilador C | compilar os parsers do nvim-treesitter |
| `node` e `npm` | o Mason instala a maioria dos servidores com npm |
| `ripgrep` e `fd` | busca de texto e de arquivos (picker) |
| `lazygit` e `git-delta` | interface git e renderizador de diff |
| **Nerd Font** no terminal | ícones (uso a GeistMono Nerd Font no Ghostty) |
| `claude` ([Claude Code](https://claude.com/claude-code)) | opcional, para a integração com o agente |

Para linguagens específicas, o toolchain precisa existir na máquina (`go`, `python3`, `php`, `cargo`).

No Arch: `sudo pacman -S neovim git ripgrep fd lazygit git-delta tree-sitter-cli nodejs npm`.

## Instalação

```sh
git clone https://github.com/castrogusttavo/nvim-config ~/.config/nvim

# Config do lazygit (fica fora de ~/.config/nvim)
mkdir -p ~/.config/lazygit && ln -sf ~/.config/nvim/lazygit/config.yml ~/.config/lazygit/config.yml

nvim
```

Na primeira abertura, o Neovim instala sozinho:
1. os **plugins** (`vim.pack`);
2. os **servidores LSP e formatadores** (Mason, pelo `mason-tool-installer`);
3. os **parsers do Treesitter** (compilados na hora).

Isso leva alguns minutos e precisa de internet. Se algo ficar pela metade, feche, abra de novo e rode
`:MasonToolsInstallSync`. O `nvim-pack-lock.json` não é versionado, então os plugins vêm na versão mais nova.

## Estrutura

```
init.lua                       carrega tudo, nesta ordem
lua/castro/
├── config/
│   ├── options.lua            opções gerais, ui2 e dobras por Treesitter
│   ├── keymaps.lua            atalhos que não dependem de plugin
│   ├── autocmds.lua
│   ├── commands.lua           :ToggleFormatter
│   └── workarounds.lua        conserto de um bug do Neovim que afeta o codediff
├── plugins/
│   ├── init.lua               lista de plugins (um único vim.pack.add)
│   ├── ui.lua                 tema, lualine, incline, snacks, tabline
│   ├── treesitter.lua
│   ├── editor.lua             completion, formatação, git, cores
│   ├── lsp.lua                Mason, servidores, diagnósticos, :TsServer
│   ├── util.lua               oil, which-key, Claude Code
│   └── keymaps.lua            atalhos que usam plugins (carregado por último)
└── utils/                     ignore, lsp, theme, icons, tabline, lualine, lazygit, editor
after/lsp/                     ajustes por servidor (o Neovim 0.12 mescla automaticamente)
lazygit/config.yml             config do lazygit (ver Instalação)
themes/ e colors/              temas monochrome e min (JSON do lumen-text + conversor em lua/castro/themes/vscode.lua)
```

## Atalhos

O **leader é a barra de espaço**. Aperte Espaço e espere para o which-key mostrar as opções, ou use `;k`
para buscar um atalho pelo nome. A lista pronta para consulta está em **[CHEATSHEET.md](CHEATSHEET.md)**.

**Núcleo**

| Teclas | Ação |
|---|---|
| `x`, `<leader>d`, `<leader>c`, `<leader>p` | apagar / alterar / colar sem usar o registro de cópia |
| `+` / `-` | incrementa / decrementa número |
| `Ctrl+a` | seleciona tudo |
| `te` / `tc` | nova aba / fecha a aba |
| `Tab` / `Shift+Tab` | próxima / anterior aba |
| `ss` / `sv` | divide a janela (horizontal / vertical) |
| `sh` `sj` `sk` `sl` | move entre janelas |
| `Alt+o` | avança na jump list (`Ctrl+o` volta) |
| `<leader>bd` | fecha buffers ocultos |
| `ZR` | reinicia o Neovim (salve antes com `:wa`) |

**Picker e explorador**

| Teclas | Ação |
|---|---|
| `;f` / `;r` | busca arquivos / busca texto |
| `;;` | reabre o último picker |
| `\\` | lista buffers |
| `;e` / `;n` / `;h` | diagnósticos / notificações / hunks do git |
| `sf` | explorador de arquivos (oil); `h` sobe, `q` fecha |
| `]]` / `[[` | próxima / anterior ocorrência da palavra |

**LSP e código**

| Teclas | Ação |
|---|---|
| `gd` `gD` `gy` `gr` | definição / declaração / tipo / referências |
| `gI` | definição real (pula `.d.ts`) ou implementação |
| `K` / `gK` | documentação / assinatura |
| `Ctrl+j` | próximo diagnóstico |
| `<leader>ca` / `<leader>cr` / `<leader>cR` | code action / renomear símbolo / renomear arquivo |
| `<leader>f` | formata (também formata ao salvar) |
| `;c` | chamadas de entrada |

**Git**

| Teclas | Ação |
|---|---|
| `;g` | lazygit (`e` abre o arquivo na janela de origem) |
| `<leader>gb` / `<leader>gB` | blame da linha / do buffer |
| `<leader>go` | abre o arquivo como estava no commit da linha |
| `<leader>gh` / `<leader>gs` | stage do hunk / do buffer |
| `<leader>gd` | overlay do diff (mini.diff); `]c` / `[c` navegam entre hunks |
| `<leader>dv` / `<leader>dh` / `<leader>dH` | codediff / histórico do arquivo / do repositório |
| `:GitLink` | copia a URL do GitHub da linha |

**Agente (Claude Code)**

O Claude roda **num terminal separado**, não dentro do Neovim (o `ZR` mataria um terminal embutido).
Abra o projeto no Neovim, e em outra aba do terminal, na mesma pasta, rode `claude --ide`
(ou `/ide` dentro de uma sessão já aberta). Com **mais de um Neovim aberto no mesmo projeto** o
`--ide` não escolhe sozinho: use `/ide` e selecione o certo, ou feche o que sobrar.

| Teclas | Ação |
|---|---|
| `<leader>as` (visual) | envia a seleção para o Claude |
| `<leader>ab` | adiciona o buffer atual ao contexto |
| `<leader>as` (no oil) | adiciona o arquivo sob o cursor |
| `<leader>aa` / `<leader>ad` | aceita / recusa o diff proposto (`:w` aceita, `:q` recusa) |
| `<leader>ai` | status da conexão |
| `<leader>yf` / `<leader>yp` | copia o caminho do arquivo com `#L<linha>` (relativo / absoluto) |
| `<leader>cc` (visual) | copia a seleção como bloco de código Markdown |
| `<leader>j` | abre o `package.json` do projeto |

Se a conexão falhar: `:checkhealth claudecode`.

## Comandos úteis

| Comando | O que faz |
|---|---|
| `:Theme` (ou `<leader>ut`) | escolhe o tema: solarized-osaka, **monochrome** e **min** dark/light (do lumen-text), **kanagawa** wave/dragon/lotus, **matte black** ou as 6 variantes do gruvbox. A escolha é lembrada |
| `:TsServer [vtsls\|tsgo]` | alterna o servidor de TypeScript (vtsls ou o TypeScript 7 nativo). Sem argumento, mostra o atual |
| `:ToggleFormatter` | liga/desliga a formatação ao salvar no buffer atual |
| `:Mason`, `:MasonToolsInstallSync` | gerencia / instala servidores e formatadores |

## Linguagens

Servidores e formatadores instalados pelo Mason:

| Linguagem | LSP | Formatação |
|---|---|---|
| TypeScript / JavaScript | vtsls (ou tsgo), eslint, oxlint, tailwindcss | oxfmt (se o projeto tiver `.oxfmtrc.json`) ou prettier |
| CSS, HTML, JSON, YAML, TOML, Bash | cssls, html, jsonls, yamlls, taplo, bashls | oxfmt/prettier, shfmt |
| Lua | lua_ls | stylua |
| Rust | rust-analyzer | LSP |
| Python | basedpyright, ruff | ruff |
| Go | gopls | goimports + gofumpt |
| PHP | intelephense | LSP |

Para adicionar uma linguagem: inclua o pacote em `ensure_installed` e o servidor na lista de
`lsp.enable` em `lua/castro/plugins/lsp.lua`, e o formatador em `conform` (`plugins/editor.lua`).
**Sempre use `require("castro.utils.lsp").enable`** em vez de `vim.lsp.enable`: ele desliga os
observadores de arquivo do cliente.

## Pastas ignoradas

`node_modules`, `.next`, `dist`, `build`, `target`, `.venv`, `vendor` e outras ficam fora de tudo
(picker, oil, `wildignore`, tailwind, tsserver). A lista única está em `lua/castro/utils/ignore.lua`.
Isso importa: o Neovim não permite excluir essas pastas dos observadores de arquivo do LSP, e varrê-las
bloqueava o editor por vários segundos.

## Desempenho: o que já foi medido

- **Primeiro arquivo TypeScript da sessão:** cerca de 0,5 s a mais, por causa da compilação das queries do
  Treesitter (inerente à gramática de TS).
- **Preview do oil:** desligado para arquivos acima de 100 KB (lockfiles e `.tsbuildinfo` travavam o editor).
- **Tailwind:** os observadores de arquivo do cliente ficam desligados para todos os servidores.

## Créditos dos temas

- **monochrome-dark / monochrome-light:** do projeto lumen-text.
- **min-dark / min-light:** [Min Theme](https://github.com/miguelsolorio/min-theme) de Miguel Solorio (licença MIT,
  aviso em `themes/NOTICE-min-theme.txt`).

Os JSONs ficam em `themes/` no formato de tema do VS Code, e `lua/castro/themes/vscode.lua` converte para o
Neovim (cores de interface e de sintaxe, com valores derivados quando o tema não define algum). Para adicionar
outro tema nesse formato: copie o JSON para `themes/`, crie `colors/<nome>.lua` chamando
`require("castro.themes.vscode").load("<nome>", "dark"|"light")` e inclua em `lua/castro/utils/theme.lua`.

## Estado local (não versionado)

Guardado em `~/.local/share/nvim/`, por máquina: `theme` (tema escolhido) e `ts_server` (vtsls ou tsgo).
