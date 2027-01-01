# Bound by the Scythe

**Gênero:** 3D Hack and Slash  
**Engine:** Godot 4  
**Escopo da Jam:** Vertical Slice jogável com blockout

---

## Sinopse

Em meio à guerra final entre o Céu e o Inferno, um soldado encontra uma foice caída no campo de batalha. Ao tocá-la, a arma desperta e começa a falar em sua mente, tentando assumir o controle. Agora ele se vê no meio do conflito, lutando tanto contra as forças do Céu e do Inferno quanto contra a própria arma que carrega.

---

## Core Loop

1. O jogador se move pela arena
2. Encontra e enfrenta inimigos
3. Usa ataques básicos e habilidades da foice
4. A foice acumula possessão conforme é usada
5. O jogador precisa gerenciar o risco de perder o controle
6. Limpa a área ou morre e recomeça

---

## Mecânicas Principais

| Mecânica | Descrição | Prioridade |
|----------|-----------|------------|
| **Movimento** | Andar, correr e dash | Alta |
| **Ataque Básico** | Combo simples de 2–3 hits com a foice | Alta |
| **Habilidade da Foice** | Ataque especial (spin ou golpe carregado) | Média |
| **Possessão** | Barra que sobe ao usar a foice. Quando cheia, a foice tenta assumir o controle | Média |
| **Inimigo** | 1 tipo de inimigo com ataque simples | Alta |
| **UI** | Barra de vida e barra de possessão | Alta |

---

## Vertical Slice

- 1 arena (blockout com plataformas simples)
- 1 tipo de inimigo
- Player com modelo do Mixamo + foice placeholder
- Reinício ao morrer

---

## Fora de Escopo (por enquanto)

- História completa e cutscenes
- Múltiplos tipos de inimigos
- Múltiplas habilidades
- Inventário ou progressão complexa
- Mapa grande ou exploração aberta

---

## Notas Técnicas

- Personagem e animações baseados em assets do Mixamo
- Modelos iniciais em blockout / low poly
- Foco em gameplay jogável antes de polimento visual
