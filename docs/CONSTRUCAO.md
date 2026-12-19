# Construção da adaptação

O pacote é reproduzido a partir dos recursos do jogo Windows 0.6.5. Os scripts Python usam apenas a biblioteca padrão.

## Requisitos

- Python 3.10 ou superior.
- Arquivo `oh-my-git.pck` da distribuição oficial [0.6.5 para Windows](https://blinry.itch.io/oh-my-git).

SHA-256 da base testada:

```text
76478f64de103a8f7342fa31f9fde2a1e8d46da6411d20b5e7e6ab8bc22f200e
```

## Gerar o pacote

Na raiz do repositório:

```powershell
python traducao/montar.py "C:\caminho\oh-my-git.pck" build
```

O arquivo gerado fica em `build/oh-my-git-pt-BR.pck`. O hash do pacote já incluído na revisão inicial é:

```text
d07ae69eaab65476787fc18e5cb418b6d60abd7c24c6293c4c14145dfa886549
```

`pt1.txt`, `pt17.txt` e `pt45.txt` contêm a localização das definições de fase. `cartas.txt` contém as descrições de cartas, `literals.txt` os textos de exemplos dependentes de validação e `menu_pt.py` os rótulos da interface. `localizacao.gd` adapta os títulos dinâmicos dos capítulos e rótulos de repositórios.

Para testar uma alteração na tradução, substitua o PCK na sua cópia de teste pelo gerado em `build`. Confira a inicialização, as condições de vitória e a legibilidade do conteúdo. O diretório [patch](../patch) também mantém os dois scripts de execução e a configuração do Godot 3.

O script verifica a versão de entrada, preserva a sequência de fases e os recursos gráficos, calcula os hashes de cada recurso e relê o PCK criado para conferir seu conteúdo.
