# Čluny (pracovní název)
Všechny texty, které vidí hráč, jsou anglicky.
Hra pro Roblox: pluj člunem, chytej zvířátka, odvez je k molu, kupuj lepší čluny a vylepšení.

- `Cluny.rbxlx` je hra. Otevři ji v Roblox Studiu a zmáčkni Play.
- `src/shared/Config.luau` má všechna čísla: šance, časy obnovy, ceny, rychlosti a jména.
- Zdroj pravdy je `src`. Do otevřeného Studia se pošle `python tools/studio.py sync`, svět postaví `python tools/studio.py world`.
- Hotové modely patří do `ReplicatedStorage.CreatureModels` pod jménem `z<oblast>_r<vzácnost>` (třeba `z1_r3`). Bez modelu hra ukáže dočasnou postavičku.
- Zkoušky jsou v `tools/tests`. Mince pro zkoušení: ve Studiu za běhu nastav na serveru hráči atribut `TestCoins`.
- Dvě měny: za ulovená zvířátka jsou perly, za perly vajíčka z automatu, mazlíčci v ohradě vyrábějí coiny, za coiny jsou čluny a vylepšení.
- Každý člun má vlastní vylepšení (tabulky `BOATS` a `FIT`). Nová oblast = další řádek v `ZONES`, jména v `NAMES`, vajíčko v `EGGS`. `mood` je barva světla, vzduchu a vody.
- Zvuky jsou v tabulce `SOUNDS`, jiné najde `python tools/find_sound.py "dotaz:min:max"`.
- Fotky všech částí mapy: `python tools/tests/photos.py`. Cena vykreslení: `tools/tests/cost.py`.
