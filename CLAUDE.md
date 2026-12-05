# CLAUDE.md — wow-core-addon

Addon do jogo `RCLootCouncil_WowTracker` (repositório `Jlucas93/RCLootCouncil_wowtracker`, pasta local `wow-core-addon`): Lua 5.1 do WoW, **módulo do RCLootCouncil**: coluna "BiS" na janela de votação, com o BiS que o Core
cadastra no site. Plano e decisões: [`../PLANO-ADDON-RCLOOT.md`](../PLANO-ADDON-RCLOOT.md). Visão geral:
[`../CLAUDE.md`](../CLAUDE.md).

## Como o dado chega

O jogo não acessa a internet. São dois caminhos, e vale o **gerado mais recentemente** (`geradoEm`): o app de Windows
(1.9.0+) grava o texto em `AddOns/RCLootCouncil_WowTracker_Data/Data.lua` (global `RCLootCouncil_WowTrackerFeed`; pasta
separada para o CurseForge e o Wago não apagarem; carregada antes por `## OptionalDeps`), ou o raid leader copia um texto no site (aba BiS da Raid, "Código do addon",
`GET /api/cores/:id/bis-export/import-string`) e cola no jogo com `/wt import`. O addon guarda o texto em
`RCLootCouncil_WowTrackerDB.code` (SavedVariables, por conta) e remonta o índice a cada login. Atualizar o addon não
apaga o dado.

Formato (gerado por `wow-core-api/src/domain/bis/bis-export.ts`):

```
WT1:<geradoEm unix>:<checksum>:Nome-Realm=itemId.SLOT[*],...;Outro-Realm=...
```

- `*` = obtido. Checksum `(s × 31 + byte) mod 16777213` sobre os bytes UTF-8 do corpo.
- **Mudou o formato:** suba a versão (`WT2`) nos dois lados, no mesmo momento. O addon recusa versão que não conhece.
- Espaços e quebras de linha são removidos antes de ler (a caixa do jogo pode quebrar a colagem).

## Arquivos

| Arquivo            | O que faz                                                                                   |
| ------------------ | ------------------------------------------------------------------------------------------- |
| `Data.lua`         | lê e valida o código, escolhe entre o colado e o do app, guarda o índice, `Lookup(candidato, itemID)` → `BIS`, `OBTAINED`, `NOT_BIS`, `NO_DATA` |
| `Core.lua`         | módulo `RCWowTracker` do RCLootCouncil, SavedVariables, `/wt` e `/wowtracker`                |
| `Import.lua`       | janela de colar (AceGUI, que vem com o RCLootCouncil)                                        |
| `VotingColumn.lua` | coluna `wowtrackerBis` depois de "response", pela API `RCVotingFrame:AddColumn` (RCLootCouncil 3.26+) |

## Regras

- **Casamento do candidato:** `Data.NormalizeName` tira espaço, hífen e apóstrofo do realm e põe tudo em minúsculas, nas
  duas pontas. O RCLootCouncil usa `Nome-Realm` com o realm sem espaços.
- **Casamento do item:** pelo `itemID` do link do item da sessão. O `itemID` é o mesmo em todas as dificuldades (a
  dificuldade vem dos bonus IDs), então "é BiS" não depende da dificuldade. "Já tem" não diz de qual dificuldade.
- **Honestidade:** sem dado do candidato é `—`, nunca "não é BiS". Código com mais de 7 dias deixa o cabeçalho
  "BiS (velho)" e avisa no login.
- Só usa bibliotecas que o RCLootCouncil já carrega (Ace3 via `LibStub`); nada é embutido aqui.
- `## Interface:` do `.toc` acompanha o do RCLootCouncil; patch novo exige subir.
- Textos para o jogador em português.

## Testes

`npm install` uma vez e `npm test`: confere a sintaxe Lua 5.1 dos arquivos (`luaparse`) e roda o `Data.lua` numa VM Lua
(`fengari`) contra `tests/fixtures/import-code.txt`, gerado pela função da API. A coluna e a janela só se testam no jogo:
`/wt import`, depois `/rc test`.

## Publicação

Tag `vX.Y.Z` dispara `.github/workflows/release.yml`: roda os testes e o BigWigsMods/packager publica no CurseForge e no
Wago (`.pkgmeta`, pasta `RCLootCouncil_WowTracker`). Precisa dos secrets `CF_API_KEY` e `WAGO_API_TOKEN` no repositório e
de `## X-Curse-Project-ID:` (CurseForge **1849308**, `rclootcouncil-wowtracker`, já no `.toc`) e `## X-Wago-ID:` (falta criar o projeto no Wago) no `.toc`. O `CF_API_KEY` já está no GitHub; sem `WAGO_API_TOKEN` o empacotador pula o Wago. O RCLootCouncil entra como dependência obrigatória pelo `.pkgmeta`. Logo dos sites em `assets/logo.png` (fora do pacote). Suba o `## Version:` e o
`CHANGELOG.md` junto.

## Instalar para testar (sem CurseForge)

Pelo app de Windows (1.8.0+): Configurações do app → "Addon do RCLootCouncil" → Instalar. O app leva a cópia desta pasta
que existia quando foi compilado (`wow-core-app/scripts/build.mjs`); para testar uma mudança, recompile o app (`npm run dev`
em Windows). À mão:

Copie os arquivos `.toc` e `.lua` para `World of Warcraft\_retail_\Interface\AddOns\RCLootCouncil_WowTracker\` (a pasta
precisa ter esse nome, igual ao `.toc`).
