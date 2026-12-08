# dotfiles

Configuration personnelle gérée avec [chezmoi](https://www.chezmoi.io/). Ciblé macOS.

## Installation sur un nouveau Mac

```sh
brew install chezmoi   # ou: sh -c "$(curl -fsLS get.chezmoi.io)"
chezmoi init --apply zecaptus/dotfiles
```

chezmoi demande le profil (`pmu` ou `perso`) au premier `init`, puis le mémorise
dans `~/.config/chezmoi/chezmoi.toml`. Voir [Profils](#profils).

`chezmoi apply` déploie les fichiers puis exécute les scripts d'installation.
Ils sont rejoués uniquement quand leur contenu change (`run_onchange_`) et
n'installent que ce qui manque.

Après l'installation, créer à la main `~/.zshrc.local` (voir [Secrets](#secrets)).

## Profils

| | `pmu` | `perso` |
|---|---|---|
| Git | Steeve Pitis, steeve.pitis@pmu.fr | Captus, steeve.pitis@gmail.com |
| `.zshrc` | base commune + variables pmu (Kiwi, Bedrock/Claude, Rancher Desktop) + chargement de `~/.zshrc.local` | base commune seulement |
| Ghostty | base commune + raccourci `cmd+shift+r` (pmu-xload) | base commune |
| nvim, AeroSpace, `.zprofile`, paquets | identiques | identiques |

Le profil se règle dans `[data] profile = "..."` de `~/.config/chezmoi/chezmoi.toml`.
Pour changer de profil : modifier cette valeur, puis `chezmoi apply`.
Pour ajouter une variante, utiliser dans un template `{{ if eq .profile "pmu" }}...{{ end }}`
(les fichiers concernés ont l'extension `.tmpl`).

## Ce qui est installé

Script : `run_onchange_install-packages.sh.tmpl` (macOS uniquement).

| Type | Contenu |
|---|---|
| Base | Homebrew, oh-my-zsh |
| Plugins oh-my-zsh | zsh-autosuggestions, zsh-syntax-highlighting, you-should-use, zsh-bat |
| Applications (casks) | Ghostty, AeroSpace, claude-code, font-symbols-only-nerd-font |
| Outils | git, node, neovim, ripgrep, fd, lazygit, bat, tree-sitter-cli, atuin, freeze (`charmbracelet/tap`) |
| Polices | Operator Mono Lig, copiée dans `~/Library/Fonts` (`run_onchange_install-fonts.sh.tmpl`) |

## Où sont les configs

| Dépôt | Destination |
|---|---|
| `dot_zshrc.tmpl` | `~/.zshrc` (selon le profil) |
| `dot_zprofile` | `~/.zprofile` |
| `dot_gitconfig.tmpl` | `~/.gitconfig` (selon le profil) |
| `dot_aerospace.toml` | `~/.aerospace.toml` (macOS uniquement) |
| `private_dot_config/ghostty/config.tmpl` | `~/.config/ghostty/config` (selon le profil) |
| `private_dot_config/nvim/` | `~/.config/nvim/` (LazyVim) |
| `private_dot_config/git/ignore` | `~/.config/git/ignore` |
| `fonts/` | copié dans `~/Library/Fonts`, non déployé dans `~` |

Les plugins de nvim se téléchargent au premier lancement (versions fixées par
`lazy-lock.json`). Mason installe ensuite biome, prettier, css-lsp et
cssmodules-language-server.

## Secrets

Profil pmu uniquement. Ce dépôt est public : les secrets ne doivent jamais y être commités.
`~/.zshrc` charge `~/.zshrc.local` s'il existe. Ce fichier n'est pas suivi
(droits 600) et contient :

```sh
export MANGO_ENV_KEY=...
export NPM_TOKEN=...
export AWS_BEARER_TOKEN_BEDROCK=...
export KIWI_ENV_KEY=...
```

## Non suivi

- `~/.zshrc.local` : secrets.
- `~/.ssh/config` : IP et utilisateurs internes.
- Rancher Desktop : le bloc `PATH` est dans `.zshrc`, mais l'application n'est pas installée par le script.

## Usage courant

```sh
chezmoi diff               # voir ce qui changerait
chezmoi apply              # appliquer le dépôt sur la machine
chezmoi re-add <fichier>   # reporter une modification locale dans le dépôt
chezmoi add <fichier>      # suivre un nouveau fichier
```

`chezmoi add` et `re-add` committent et poussent automatiquement. Vérifier
qu'un fichier ne contient aucun secret avant de l'ajouter.

Le dossier `.git` d'un clone (ex. nvim) est ignoré via `.chezmoiignore`.
