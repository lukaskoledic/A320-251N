# Licenc és szerzői jog: közzététel nyílt forrásként

Röviden: a gép nagy részét nyugodtan közzéteheted nyílt forrásként, de van benne egy rész, ami nem nyílt forrású, és az gondot okozhat. Ez nem jogi tanács, csak azt foglalja össze, ami a fájlokban található.

## Ami rendben van – GNU GPL v2

A repó gyökerében és a `FA_A320` mappában is van `LICENSE`, mindkettő GPL v2. A `FA_A320/README.copyright.md` a FlightGear A320 szerzőit nevezi meg (Josh Davidson, Jonathan Redpath és társaik). A 3D modell, vagyis a külső és a belső tér, innen származik.

A GPL v2 megengedi, hogy módosítsd és újra közzétedd. A feltételek:

- a licencet és a szerzői jogi megjegyzéseket benne kell hagyni (`LICENSE`, `README.copyright.md`, `THANKS.md`);
- jelezni kell, mit változtattál (ezt a README „2. Changes” része már megteszi);
- a forrásnak elérhetőnek kell lennie (ez egy nyílt repóval megoldott);
- a saját hozzáadásaid is GPL v2 alá kerülnek, tehát mások is szabadon felhasználhatják.

A `THANKS.md` még két külső elemet sorol fel: egy CC0 licencű hangot és a FlyByWire ECAM betűtípusát (GPL). Ezek rendben vannak.

## A probléma – a Laminar Research kódja

- A 84 Lua scriptből 52 fejlécében ez áll: `COPYRIGHT © 2021, 2022 Alex Unruh / LAMINAR RESEARCH - ALL RIGHTS RESERVED`. Ezek az X-Plane gyári A330-asából jönnek (az `A333.*` modulok). Az „All rights reserved” azt jelenti, hogy **nem nyílt forrásúak**, és szigorúan véve az engedélyük nélkül nem terjeszthetők, módosítva sem.
- A README szerint a műszerkijelzők is a Laminartól vannak. Valószínűleg ide tartoznak a `cockpit_3d` grafikái és talán az `fmod` hangfájlok egy része is. Az `A320.snd` például közvetlenül a gyári A330 hangbankjára hivatkozik.
- Hogy az eredeti feltöltő (MAD-Simulations) már nyilvánosan közzétette, az nem ad jogot a terjesztésükre.
- Ráadásul a GPL elvileg nem engedi, hogy egy GPL-es művet „minden jog fenntartva” részekkel együtt terjessz. Az, hogy a külön Lua fájlok „egyszerű egymás mellé rakásnak” számítanak-e, vitatható.

## Kisebb kockázat – védjegyek

Az Airbus név és a légitársasági festések (Lufthansa, British Airways, Delta, Qatar stb.) védjegyek. Ingyenes szimulátoros kiegészítőknél ezt általában eltűrik, de érdemes egy rövid nyilatkozatot írni a README-be, hogy nincs kapcsolat a cégekkel, és nem hivatalos termék.

## Lehetőségek, a legbiztosabbal kezdve

1. **Engedélyt kérsz a Laminar Researchtől** a módosított A330-as scriptek és grafikák terjesztésére. Ez a legegyszerűbb, ha igent mondanak.
2. **Csak a saját és a GPL-es részeket teszed közzé**, a Laminar-fájlokat kihagyod vagy újraírod. Ez a legbiztosabb, de sok munka, mert a rendszerlogika nagy része ezekre épül.
3. **Kiadod, ahogy most van.** Sok hasonló ingyenes mod így jelenik meg, és nem mindig van belőle baj, de jogilag ez a legbizonytalanabb.

Ha nagyon fontos, kérdezz meg egy jogászt, vagy írj közvetlenül a Laminarnak. Ha szeretnéd, összegyűjthető, pontosan mely fájlok vannak Laminar-copyright alatt, és a README-be megírható a licenc- és védjegy-nyilatkozat.
