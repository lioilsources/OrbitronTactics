# ROADMAP — OrbitronTactics

Archion: Flutter šachová varianta s bitvami v aréně, AI, Supabase multiplayerem, světy a obchodem + rozpracovaný web port v Babylon.js.

Rozdíl mezi plánem a skutečným stavem k **31. 12. 2026**, ověřeno proti hlavní větvi repa. Co z repa ověřit nejde, je označené „neověřeno“.

## Stav

- Stav: aktivní (v1.1.0 s Ol1n Pass)
- Poslední commit 2026-12-23
- Sdílené balíčky: Ol1n Pass, žádost o hodnocení; chybí telemetrie

## Zbývá

- [ ] Babylon.js web: hotová fáze F0 (deska, výběr figurky); F1 pravidla P0 se zlatými vektory z Dartu, F2 bitva v aréně, F3 AI, hostování pod `/play/` čeká na přepnutí zdroje Pages (`babylon/PORT.md`, `.github/workflows/web.yml`)
- [ ] Supabase multiplayer: E2E test na dvou zařízeních, reconnect, úklid starých her, auth a serverová validace tahů; starší checklisty (30 nezaškrtnutých) jsou částečně předběhnuté (RLS, `join_game`, cron už jsou) (`Prompts/03-PLAN-supabase-cloud.md`, `Prompts/02-PLAN-mock-networking.md`) (neověřeno)
- [x] Robot „dvojník“: dva telefony hrají náhodné partie (online i Wi-Fi) a po každé události se porovnají; opravený souboj a power fields po Wi-Fi (`test/features/game/data/two_phones_bot_test.dart`)
- [ ] Souboj po Wi-Fi vyzkoušet na dvou skutečných telefonech
- [ ] Skin packy „frakce“: PoC Nebe × Peklo, další fáze 1–3 (`factions.yaml`, `gen_pieces`, skin pack s manifestem); rozhodnout licenci/model a první dávku párů (`Prompts/13-PLAN-frakce.md` §6–7)
- [ ] Vlna 3 po vydání: témata desky, profil v lobby, booster kreditů; nové flotily potřebují nástroj na sprity (`Prompts/10-RELEASE-checklist.md` „Co z plánu není hotové“)
- [ ] Světy, deska a jednotky: dokončit kroky 4–5 plánu 14 (boj zblízka do `main` a do hry), zčásti hotové v 24. 11. (`Prompts/14-PLAN-svet-deska-jednotky.md`, `CHANGELOG.md`) (neověřeno)
- [ ] Poslechnout hudbu Retro Arcade před dalším vydáním (`Prompts/10-RELEASE-checklist.md`)

## Údržba

Po milníku odškrtni hotové, doplň nové a oprav datum. Podrobnosti patří do plánů, tady je jen výtah.
