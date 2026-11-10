# Brazilian Portuguese (pt_BR) glossary

Brazilian Portuguese, `você` implied; buttons are infinitives (`REINICIAR`, `COMPRAR`), hints use the
imperative (`ESCOLHA UMA`, `TOQUE EM PULAR`, `APERTE`). Brazilian gamer vocabulary (`SKIN`, `SAVE`,
`TICKET`, `PULAR`, `TELA CHEIA`). ALL CAPS with accents (`Á Â Ã À Ç É Ê Í Ó Ô Õ Ú`). Western digits,
`.` decimals. Plurals (`n > 1`): form 0 = 0 and 1, form 1 = 2 and up. Widths measured with the slimy
font advances (`assets/fonts/pixel.fnt`, 16 px titles x2).

## Kept names

| English | Portuguese |
|---|---|
| SLIME TIME | SLIME TIME |
| INKKY | INKKY |
| CHAMELEON | CHAMELEON |
| SLIMAKAZE | SLIMAKAZE |

## Terms

| English | Portuguese | Note |
|---|---|---|
| slime (creature and meter resource) | SLIME (o slime) | |
| goo | GOSMA | trail, shots, goo drops |
| chalice | CÁLICE | CHALICE CONSUMED = CÁLICE DEVORADO! |
| ticket / TIX | TICKET / TIX | arcade prize tickets are "tickets" in Brazil; BILHETES did not fit the 44 px tab |
| coin | MOEDA | |
| maze | LABIRINTO; MAPA on 76 px buttons | NEW MAZE = NOVO MAPA, REPLAY MAZE = REPETIR MAPA |
| random maze | LABIRINTO ALEATÓRIO | |
| randomizer | RANDOMIZADOR | |
| level / L | NÍVEL / NV | |
| floor (Descent) | ANDAR | |
| descent / descend | DESCIDA / DESCER | |
| pot | POTE | |
| cash out | SACAR | |
| run (Descent) | PARTIDA / DESCIDA | QUIT RUN = ABANDONAR, NEW RUN = NOVA DESCIDA |
| paid run | COM PRÊMIO | |
| practice | TREINO | |
| hard / hard mode | DIFÍCIL / MODO DIFÍCIL | |
| heat | CALOR | |
| upgrade | MELHORIA | |
| tools (tab) | KIT | fits 32 px |
| hub | BASE | ENTER THE HUB = ENTRAR NA BASE |
| skin | SKIN (a skin) | feminine: NOVA SKIN, BLOQUEADA, ESCOLHIDA |
| jelly | GELATINA | |
| hat | CHAPÉU | BONÉ / GORRO / CARTOLA / COROA in item names |
| hat wheel / wheel | ROLETA DE CHAPÉUS / ROLETA | |
| spin | GIRAR / GIRO | |
| tailor | ALFAIATE | |
| wardrobe | GUARDA-ROUPA | |
| shop | LOJA | |
| trail | RASTRO | |
| paper (map) | PAPEL | |
| leap / jump | PULO / PULAR | |
| glide | DESLIZE | |
| splat (hitting a wall mid-leap) | BATIDA / BATER | |
| boon | BÊNÇÃO | |
| medal | MEDALHA (BRONZE, PRATA, OURO) | |
| best / record | MELHOR / RECORDE | |
| seed | SEMENTE | |
| attempt | TENTATIVA | |
| assist | AJUDA | |
| dry up | SECAR (SECOU) | |
| fog | NÉVOA | |
| save code | CÓDIGO DO SAVE | |
| ON / OFF | SIM / NÃO | |
| MAXED / MAX | NO MÁXIMO / MÁX. | |
| back | VOLTAR | see overflows |
| pad | CONTROLE | |
| units | S, PX, X, % kept | |

## Names chosen

Levels: CALABOUÇO SOMBRIO, MINAS MUSGOSAS, SANTUÁRIO DE ARENITO, TEMPLO SUBMERSO, TÚNEIS TÓXICOS,
CATACUMBAS SINISTRAS, FORTALEZA CONGELADA, CELA DE OBSIDIANA, CAVERNAS DE CRISTAL, CÂMARA VULCÂNICA.
Skins: LIMA, MENTA, LIMÃO, OCEANO, UVA, CARMIM, GEADA, INKKY, CHICLETE, BRASA, ARCO-ÍRIS,
CRONÔMETRO, CHAMELEON. Upgrades: MAIS SLIME, VELOCIDADE, BRILHO, FORÇA NA PAREDE. Workshop: SEGUNDO
FÔLEGO (HUD pod FÔLEGO), CARGA RÁPIDA, GRUDENTO, ÍMÃ, FARO DE GOSMA. Abilities: RIFLE DE SLIME,
BOMBA DE SLIME, SLIMAKAZE.

## Overflows (translator comments `# overflow:` in pt_BR.po)

- `common.back` VOLTAR 36 px > 32: the standard word; the BACK button needs 4 px more.
- `upgrades.tab_coins` MOEDAS 36 px > 32.
- `common.buy` COMPRAR 42 px > 40 (1 px of ink over).
- `upgrades.tab_tickets` TICKETS 40 px fits the real 44 px tab (same as English).

## Doubts for a native reviewer

- `title.tagline` ESCAPE DA NÉVOA / OU SEQUE TENTANDO: plays on "ou morra tentando".
- `heatmod.grounded.name` DE CASTIGO: pun on a grounded kid (no leaps).
- `result.choice.new_maze` / `replay_maze` use MAPA (LABIRINTO does not fit 76 px).
- `hub.station.random` RANDOMIZADOR (gamer loanword) vs. a Portuguese word.
- `ticket` = TICKET (loanword) rather than BILHETE / FICHA.
- `boon.greedy.name` GOSMA GULOSA (greedy as gluttonous), `workshop.nose` FARO DE GOSMA (GOO NOSE),
  `ability.kaze.desc` INVESTIDA (WALL DASH), `boon.sense.desc_2` A 6 CASAS (tiles).
- Story lines: 1 (PLOFT as the splat sound), 5 (UM SLIME NO MEIO DO SLIME), 7 (SLIME NÃO TREME.
  ELE BALANÇA.).
- `theme.volcanic` CÂMARA VULCÂNICA and `theme.dungeon` CALABOUÇO SOMBRIO lose the English alliteration.

## Catch-up 2026-11-10 (terms added or corrected)

PAID RUN = a run that pays out tickets (never "paid for"); SLIMAKAZE dashes INTO a wall (not through it);
the hat wheel is now the PRIZE WHEEL. Training / coach lines wrap to two lines (`HUD.show_training_line`, 192 px).

| English | Translation | ctx |
|---|---|---|
| PRIZE WHEEL | ROLETA DE PRÊMIOS | `hub.station.wheel` |
| SLIME SNIPER | SLIME ATIRADOR | `ability.rifle.name` |
| GOO GRENADE | GRANADA DE GOSMA | `ability.splat.name` |
| SLIME SENSE | SENTIDO SLIME | `ability.sense.name` |
| WALL DASH | INVESTIDA | `ability.kaze.desc` |
| PAID RUNS {left}/{total} | PARTIDAS COM PRÊMIO {left}/{total} | `hub.portal.info` |
| LURKERS: ON | ESPREITADORES: SIM | `settings.lurkers.on` |
| RELAXED: ON | RELAX: SIM | `settings.relaxed.on` |
| STREAK SAVED | SEQ. SALVA | `hub.prompt.daily_saved` |
| DAILY MAZE | LABIRINTO DIÁRIO | `hub.station.daily` |
| WEEKLY MAZE | LAB. SEMANAL | `hub.station.weekly` |
| BOARDS | PLACARES | `hub.station.boards` |
| SHOW GHOST | FANTASMA | `boards.ghost_on` |
| ACHIEVEMENTS | CONQUISTAS | `hub.menu.achievements` |
| FULL GAME | COMPLETO | `demo.full_game` |
| FULL GAME PREVIEW | PRÉVIA DO JOGO COMPLETO | `hud.area.preview` |
| COSMETICS | COSMÉTICOS | `hub.station.wardrobe` |
| DYES | TINTAS | `wheel.section.dyes` |
| SPLASHDOWN | MERGULHO | `training.name` |
| TRAINING | TREINO | `settings.training` |
| PAR {time} | PAR {time} | `hud.pod.par` |
