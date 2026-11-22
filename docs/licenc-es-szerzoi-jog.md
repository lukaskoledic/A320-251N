# Licenc és szerzői jog: közzététel nyílt forrásként

Röviden: a gép nagy részét nyugodtan közzéteheted nyílt forrásként, de van benne egy rész, ami nem nyílt forrású, és az gondot okozhat. Ez nem jogi tanács, csak azt foglalja össze, ami a fájlokban található.

## Ami rendben van – GNU GPL v2

A repó gyökerében és a `FA_A320` mappában is van `LICENSE`, mindkettő GPL v2. A `FA_A320/README.copyright.md` a FlightGear A320 szerzőit nevezi meg (Josh Davidson, Jonathan Redpath és társaik). A 3D modell, vagyis a külső és a belső tér, innen származik.

A GPL v2 megengedi, hogy módosítsd és újra közzétedd. A feltételek:

- a licencet és a szerzői jogi megjegyzéseket benne kell hagyni (`LICENSE`, `README.copyright.md`, `THANKS.md`);
- jelezni kell, mit változtattál (ezt a `docs/development-notes.md` „1. Changes” része már megteszi);
- a forrásnak elérhetőnek kell lennie (ez egy nyílt repóval megoldott);
- a saját hozzáadásaid is GPL v2 alá kerülnek, tehát mások is szabadon felhasználhatják.

A `THANKS.md` még két külső elemet sorol fel: egy CC0 licencű hangot és a FlyByWire ECAM betűtípusát (GPL). Ezek rendben vannak.

## A Laminar Research scriptjei – engedély megvan (2026. november)

- A 84 Lua scriptből mindegyik fejlécében ez áll: `COPYRIGHT © 2021, 2022 Alex Unruh / LAMINAR RESEARCH - ALL RIGHTS RESERVED` (32 fájlban a "LAMINAR" szó szóközökkel van tördelve a fejlécben, ezért egy egyszerű keresés csak 52-t talál meg belőle). Ezek az X-Plane 12 gyári A330-asából jönnek (az `A333.*` modulok).
- A Laminar Research **engedélyt adott** arra, hogy ezeket a scripteket használjuk, módosítsuk, és a gépet az x-plane.org-on közzétegyük. Az engedély szövege: [`docs/laminar-permission.md`](laminar-permission.md).
- **Feltételek:**
  - **Hivatkozás:** a README-ben és a letöltési oldalon egyértelműen ki kell írni, hogy ezek a scriptek a Laminar Research X-Plane 12 A330-ából származnak. A README-ben ez megtörtént: lásd a gyökér [`README.md`](../README.md) Credits szakaszát. A letöltési oldal itt az x-plane.org-os közzétételi oldalt jelenti (lásd [`docs/laminar-permission.md`](laminar-permission.md)); a GitLab release leírása nem az, ott a hivatkozás elhagyható.
  - **Ingyenes:** a gép nem adható el.
  - **Nyílt forrás:** a projektnek nyílt forrásúnak kell maradnia (bármilyen nyílt licenc jó; nálunk GPL v2, a GitLab-repó).
- A scriptek fejlécében a copyright-sor maradjon benne.
- **Figyelmeztetés a Laminartól:** a gyári A330 scriptjeit gyakran frissítik, és egy szimulátorfrissítés megváltoztathatja azt a logikát, amire épülnek. Érdemes ezt szem előtt tartani.

## Ami még nyitott

- **Műszerkijelzők grafikája:** a README szerint a műszerkijelzők is a Laminartól vannak (valószínűleg a `cockpit_3d` grafikák). Az engedély csak a Lua scriptekről szól, ezekre külön rá kell kérdezni a Laminarnál, vagy le kell cserélni őket.
- **Hangok:** az `A320.snd` a gyári A330 saját hangbankjára hivatkozik a felhasználó X-Plane-telepítésében (ezt nem csomagoljuk, rendben van). Az `fmod` mappában lévő négy bankfájl (`Master Bank`, `Dynamics`, `PWEngines`, `Weather`) nem egyezik a mostani gyári A330-éval; hogy honnan származnak, nem tudjuk biztosan, érdemes utánajárni.

## Kisebb kockázat – védjegyek

Az Airbus név és a légitársasági festések (Lufthansa, British Airways, Delta, Qatar stb.) védjegyek. Ingyenes szimulátoros kiegészítőknél ezt általában eltűrik; a README Credits szakasza tartalmazza a nyilatkozatot, hogy nincs kapcsolat a cégekkel, és nem hivatalos termék.
