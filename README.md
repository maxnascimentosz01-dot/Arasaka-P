# Arasaka-P (Premium)

Script modular em cadeia: o `hub.lua` monta a GUI e chama a aba inicial; cada aba termina chamando a proxima.

## Loader (executar no jogo)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/maxnascimentosz01-dot/Arasaka-P/main/loader.lua"))()
```

O `loader.lua` baixa o `hub.lua`, que baixa e executa as abas nesta ordem:

1. `hub.lua` (hub GUI + shell + estilos) -> chama `inicio.lua`
2. `inicio.lua` -> `doar.lua`
3. `doar.lua` -> `extras.lua`
4. `extras.lua` (cria aba Visual/Configuracoes + estilos) -> `calculadora.lua`
5. `calculadora.lua` -> `chat.lua`
6. `chat.lua` -> `farm_forca.lua`
7. `farm_forca.lua` (FARM FORCA + helpers compartilhados do modulo Farms) -> `farm_rebirth.lua`
8. `farm_rebirth.lua` -> `farm_boss.lua`
9. `farm_boss.lua` -> `natal.lua`
10. `natal.lua` (NATAL, incluindo NORTHEN LIGHTS AUTO com a espera de 6s) -> `encantamentos.lua`
11. `encantamentos.lua` -> `teleportes.lua`
12. `teleportes.lua` -> `pets.lua`
13. `pets.lua` -> `visual.lua`
14. `visual.lua` -> `configuracoes.lua`
15. `configuracoes.lua` -> volta para o hub, que inicia os modulos

## Arquivos

- `hub.lua`: GUI principal, shell de abas e fallbacks de HTTP.
- `inicio.lua`, `doar.lua`, `extras.lua`, `calculadora.lua`, `chat.lua`: abas/partes iniciais e utilitarios de UI.
- `farm_forca.lua`, `farm_rebirth.lua`, `farm_boss.lua`, `natal.lua`: modulo Farms dividido por aba. As partes sao registradas e executadas na mesma ordem do arquivo original via `Farms:Init()`.
- `encantamentos.lua`, `teleportes.lua`, `pets.lua`, `visual.lua`, `configuracoes.lua`: demais abas.
- `loader.lua`: atalho para executar o hub.
- `ArasakaBoot.lua`: opcao em arquivo unico (Premium, com a espera de 6s no Northern Lights).

## Observacao

O modulo Farms original tem os codigos das abas Forca/Rebirth/Boss/Natal interligados dentro de `Farms:Init()`. Por isso as partes foram separadas por aba em arquivos proprios, mas executadas na ordem original exata para preservar o funcionamento.
