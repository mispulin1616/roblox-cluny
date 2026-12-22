# Čluny (pracovní název)
Všechny texty, které vidí hráč, jsou anglicky.
Hra pro Roblox: pluj člunem, chytej zvířátka, odvez je k molu, kupuj lepší čluny a vylepšení.

- `Cluny.rbxlx` je hra. Otevři ji v Roblox Studiu a zmáčkni Play.
- `src/shared/Config.luau` má všechna čísla: šance, časy obnovy, ceny, rychlosti a jména.
- Zdroj pravdy je `src`. Do otevřeného Studia se pošle `python tools/studio.py sync`, svět postaví `python tools/studio.py world`.
- Hotové modely patří do `ReplicatedStorage.CreatureModels` pod jménem `z<oblast>_r<vzácnost>` (třeba `z1_r3`). Bez modelu hra ukáže dočasnou postavičku.
- Nahrání modelů: `python tools/upload_models.py z1_r1` (pošle `models/z1_r1.glb` na Roblox), pak `python tools/place_models.py` (vloží je do hry, nastaví velikost a směr). Kontrola vzhledu: `python tools/tests/portraits.py` a `tools/sheet.ps1`.
- Hra je uložená na Robloxu jako soukromá, `tools/studio.py save` ukládá tam. Místní `Cluny.rbxlx` je jen starší záloha.
- Zkoušky jsou v `tools/tests`. Mince pro zkoušení: ve Studiu za běhu nastav na serveru hráči atribut `TestCoins`.
- Dvě měny: za ulovená zvířátka jsou perly, za perly vajíčka z automatu, mazlíčci v ohradě vyrábějí coiny, za coiny jsou čluny a vylepšení.
- Každý člun má vlastní vylepšení (tabulky `BOATS` a `FIT`). Nová oblast = další řádek v `ZONES`, jména v `NAMES`, vajíčko v `EGGS`. `mood` je barva světla, vzduchu a vody. `rebirth` = po kolikátém rebirthu se moře otevře, `island` = velký ostrov, `air` = co poletuje vzduchem (`src/client/Air.luau`). Plavby po rebirthu (startovní člun, ceny) jsou v `VOYAGES`. Celou cestu do lávového moře zkouší `tools/tests/ember_play.py`, jakékoli pozdější moře `tools/tests/voyage.py 6` (obrázky `tools/tests/bigisland.py 6`).
- Zvuky jsou v tabulce `SOUNDS`, jiné najde `python tools/find_sound.py "dotaz:min:max"`.
- Fotky všech částí mapy: `python tools/tests/photos.py`. Cena vykreslení: `tools/tests/cost.py`.

- Plot kolem ohrad modeluje `tools/build_fence.luau` (spouští se samo po `world`, jde pustit i zvlášť). Obrázky: `python tools/tests/fence.py po`.
- Voda: vlny počítá `src/shared/Waves.luau` (stejně pro čluny, zvířátka i pěnu, výška je `swell` v Configu), pohyb, brázdu a šplouchání dělá `src/client/Water.luau`, pěnu u břehů staví `tools/build_water.luau`. Testy: `tools/tests/sail_all.py`, `splash.py`, `shore.py`, video `film.py`.
- Molo modeluje `tools/build_pier.luau`. Obrázky: `python tools/tests/pier.py po`, chůze a nástup do člunu: `python tools/tests/pier_walk.py` (ve hře).

## Calm Lagoon: cesta plná objevování

První moře má ručně rozvržená místa v `src/shared/MapData.luau`: skalní hráz se třemi branami, kaňon, jeskyni, vrak, dvě zátoky, pět truhel a proudy. Krajinu z nich staví `tools/build_world.luau`, truhly, šipky proudů a zlatý příliv kreslí `src/client/Lagoon.luau`. Čísla jsou v `Config.CHEST`, `TIDE`, `CURRENT` a `COVE_ROLLS`. Zkoušky: `tools/tests/lagoon.py 5` (člun všude propluje a otevře truhly), `tools/tests/tide.py` (dvojnásobné perly), `tools/tests/twin.py` (dvojitá síť), `tools/tests/tris.py` (co stojí nejvíc trojúhelníků). Podoba před přestavbou je git značka `pred-objevovanim`.
