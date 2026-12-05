# Toolbox Scripts

Coleção de scripts para inicializar projetos com stacks pré-configuradas.

## Instalação

### A partir do repositório clonado

```bash
git clone https://github.com/jrcarls/toolbox-fast-scripts.git
cd toolbox-fast-scripts
./install.sh
```

### Instalação em uma linha

```bash
curl -fsSL https://raw.githubusercontent.com/jrcarls/toolbox-fast-scripts/main/install.sh | bash
```

O instalador cria o comando global `tb` em `~/.local/bin/tb` (via symlink). Caso `~/.local/bin` não esteja no seu `PATH`, o próprio instalador exibirá o comando para adicioná-lo ao `.bashrc` ou `.zshrc`.

Qualquer nova pasta no formato `<stack>/setup_*.sh` fica disponível automaticamente sem precisar reinstalar.

## Como usar

Depois de instalado, execute `tb` de qualquer diretório:

```bash
tb django meu_projeto   # inicializa um projeto com a stack escolhida
tb django               # modo interativo da stack
tb                      # abre o menu interativo de stacks
tb list                 # lista todas as stacks disponíveis
tb update               # atualiza o repositório (git pull)
tb uninstall            # remove o comando tb
```

Se preferir rodar sem instalar:

```bash
bash <pasta>/setup_xxx.sh nome_do_projeto
```

Cada pasta contém o script de setup e um README com os detalhes da stack.

## Scripts disponíveis

| Comando | Tecnologia | Descrição |
|---|---|---|
| `tb django` ([docs](django/README_setup_django.md)) | Python / Django | Inicializa projeto Django com uv, HTMX, Alpine.js, Tailwind + DaisyUI e autenticação |
