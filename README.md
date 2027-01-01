# Bound by the Scythe

**Versão 0.1.0.** Primeira versão numerada do jogo, em [Godot 4.8](https://godotengine.org/). O repositório ainda não tem cena principal nem conteúdo jogável. A versão do engine fica em `application/config/version` no `project.godot`.

## Sinopse

Em meio à guerra final entre o Céu e o Inferno, um soldado comum testemunha um anjo destruir um general demoníaco. A foice do demônio cai no campo de batalha.

Quando o silêncio toma o lugar, a arma começa a chamá-lo. Ao tocá-la, a foice desperta e passa a falar diretamente em sua mente, tentando tomar o controle do seu corpo.

Agora ele está preso entre dois exércitos que o querem morto e uma arma que deseja usá-lo como hospedeiro.

## Gênero

- Hack and Slash
- Ação
- 3D

## Requisitos

- Godot **4.8** (o projeto declara a feature `4.8` em `project.godot`)
- Renderer **Compatibility** (OpenGL), inclusive no mobile
- No Windows, o driver de renderização é **D3D12**
- Física 3D com **Jolt Physics**

## Como abrir

1. Instale o Godot 4.8.
2. No gerenciador de projetos, use **Import** e aponte para a pasta que contém `project.godot`.
3. Abra o projeto.

Não há cena principal (`application/run/main_scene`). O editor abre, mas **F5** só inicia o jogo depois que uma cena for criada e definida como principal em **Project → Project Settings → Application → Run**.

A janela usa stretch `canvas_items` com aspecto `expand`: a cena escala com a janela e pode mostrar mais área nas bordas quando a proporção muda.

## Estrutura

```
project.godot          configuração do engine, versão 0.1.0
icon.svg               ícone do projeto (ícone padrão do Godot)
.grok/skills/          skills do agente para a fatia vertical
addons/godot_ai/       plugin Godot AI, já habilitado no projeto
.editorconfig          UTF-8
.gitattributes         fins de linha LF
.gitignore             ignora cache do editor e export Android
```

O Git ignora `.godot/` (cache e importações geradas pelo editor) e `/android/`.

## Próximo passo

Criar a primeira cena, salvá-la no projeto e marcá-la como cena principal. A partir daí o jogo passa a rodar com F5.
