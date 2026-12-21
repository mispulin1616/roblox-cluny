# Čluny (pracovní název)
Všechny texty, které vidí hráč, jsou anglicky.
Hra pro Roblox: pluj člunem, chytej zvířátka, odvez je k molu, kupuj lepší čluny a vylepšení.

- `Cluny.rbxlx` je hra. Otevři ji v Roblox Studiu a zmáčkni Play.
- `src/shared/Config.luau` má všechna čísla: šance, časy obnovy, ceny, rychlosti a jména.
- Zdroj pravdy je `src`. Do otevřeného Studia se pošle `python tools/studio.py sync`, svět postaví `python tools/studio.py world`.
- Hotové modely patří do `ReplicatedStorage.CreatureModels` pod jménem `z<oblast>_r<vzácnost>` (třeba `z1_r3`). Bez modelu hra ukáže dočasnou postavičku.
- Zkoušky jsou v `tools/tests`. Mince pro zkoušení: ve Studiu za běhu nastav na serveru hráči atribut `TestCoins`.
