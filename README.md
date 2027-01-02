# Bound by the Scythe

**Versão 0.4.0.** Arena de blockout em [Godot 4.8](https://godotengine.org/), com o soldado em terceira pessoa, a foice, um golpe, o dash e dois inimigos. A versão fica em `application/config/version` no `project.godot`.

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

A cena principal é `scenes/ui/main_menu.tscn`. **F5** abre o menu. **Novo Jogo** entra na arena. **Esc** pausa.

A janela usa stretch `canvas_items` com aspecto `expand`: a cena escala com a janela e pode mostrar mais área nas bordas quando a proporção muda.

## Estrutura

```
project.godot          configuração do engine, versão 0.4.0
GDD.md                 escopo da fatia
scenes/                arena, menu, soldado, cone e anjo
scripts/               movimento do soldado, golpe, HUD e IA dos inimigos
assets/models/         malha e animações do Mixamo, protótipo da foice, bloco do anjo
art/                   fontes no Blender (o Godot ignora esta pasta)
icon.svg               ícone do projeto (ícone padrão do Godot)
.grok/skills/          skills do agente para a fatia vertical
addons/godot_ai/       plugin Godot AI, já habilitado no projeto
.editorconfig          UTF-8
.gitattributes         fins de linha LF
.gitignore             ignora cache do editor e export Android
```

O Git ignora `.godot/` (cache e importações geradas pelo editor) e `/android/`.

## Próximo passo

O soldado segura a foice, dá um golpe e desvia. O HUD mostra vida e possessão; a possessão ainda não sobe. O cone e o anjo andam, têm vida e atacam.
