# A320

Ez az X-Plane 12-höz készült A320 repója.

*English version: [`README.md`](README.md).*

## Telepítés

A telepítéshez töltsd le az `A320-<verzió>.zip` fájlt a projekt **Releases** oldaláról, csomagold ki az X-Plane `Aircraft` mappájába (a `FA_A320` gép mappát tartalmazza), majd indítsd el az X-Plane-t.

**Az `FA_A320` közvetlenül az `Aircraft` mappába kerüljön** (`X-Plane 12/Aircraft/FA_A320`), ne almappába, például az `Aircraft/Laminar Research`-be. Az Airbus hangjelzéseket a gép a gyári A330 hangbankjából játssza le, amit a saját mappájához viszonyított útvonalon talál meg; eggyel mélyebben az X-Plane azt írja ki, hogy "Couldn't load the sound bank! ../../Laminar Research/Airbus A330-300/fmod/Master Bank.bank", és a hangjelzések nem szólnak. A gyári A330-nak (`Aircraft/Laminar Research/Airbus A330-300`) telepítve kell lennie.

**macOS:** a mellékelt AviTab plugint az Apple nem hitelesítette (notarizálta), ezért a macOS letilthatja ("Avitab.xpl" Not Opened, "Apple could not verify..."). Kattints a **Done** gombra (ne a Move to Trash-re), lépj ki az X-Plane-ből, és futtasd egyszer a Terminálban, a saját X-Plane-útvonaladdal:

```sh
xattr -dr com.apple.quarantine "/útvonal/X-Plane 12/Aircraft/FA_A320"
```

Ez leveszi a letöltési karantén-jelölést a gép mappájáról; az X-Plane következő indításakor az AviTab betöltődik. (Az XLua plugint a Laminar Research aláírta, arra ez nem vonatkozik.)

**Tabletek a pilótafülkében:** az AviTabot futtatják, ami a géppel együtt érkezik (`FA_A320/plugins/Avitab`), így semmit nem kell külön telepíteni. Ha az `X-Plane 12/Resources/plugins` mappában már van telepített AviTabod, az X-Plane azt használja, a mellékeltet pedig kihagyja (a Log.txt jelzi, hogy az AviTab már be van töltve); a tabletek mindkét esetben működnek.

**Első repülés cold & dark állapotból:** lásd [`docs/startup-checklist.md`](docs/startup-checklist.md) (angolul). Röviden: az IRS-ek csak akkor fejezik be a beállást, ha az MCDU INIT oldalán beírod a FROM/TO-t (különben villog az ALIGN), az orrkerék-kormányzás pedig a sárga hidraulikáról megy, ezért a 2-es hajtóművet indítsd először.

## A gépről

Airbus A320neo X-Plane 12-höz: a sárkányszerkezet és a 3D modell az ingyenes FlightGear A320 egy forkja, a pilótafülke rendszerlogikáját pedig az X-Plane 12 saját, gyári Airbus-logikájából kiindulva alakítottuk át, hogy A320-asként viselkedjen, ne A330-asként, amiből átemelték. Ingyenes és nyílt forráskódú (GPL v2).

## Köszönet / szerzői jogok

- **Sárkányszerkezet és 3D modell**: a [FlightGear A320](https://github.com/legoboyvdlp/A320-family) projektből, Josh Davidson, Jonathan Redpath és közreműködőik munkája (GPL v2; lásd `FA_A320/README.copyright.md` és `THANKS.md`).
- **Rendszerlogika (XLua scriptek) és műszergrafikák**: az X-Plane 12 gyári Airbus A330-asából származnak, a **Laminar Research** munkája. Ezeket a Laminar Research engedélyével használjuk és módosítjuk itt, azzal a feltétellel, hogy a gép ingyenes és nyílt forráskódú marad, és a Laminar Research nevét feltüntetjük forrásukként, ahogy ez a szakasz is teszi.
- **Hangjelzések**: futásidőben az X-Plane 12 gyári A330-asának saját FMOD hangbankjából szólalnak meg (az `A320.snd` a `Laminar Research/Airbus A330-300/fmod/Master Bank.bank` fájlra hivatkozik; ehhez a gyári gépnek telepítve kell lennie). Semmi nincs belőle átmásolva ebbe a repóba.
- **Tablet-alkalmazás**: [AviTab](https://github.com/TeamAvitab/avitab) 1.2.0, Folke Will és a TeamAvitab munkája, változatlanul mellékelve a `FA_A320/plugins/Avitab` mappában, a GNU Affero General Public License v3 alatt (teljes szövege: `FA_A320/plugins/Avitab/LICENSE`, a felhasznált külső könyvtárak: `LICENSING.md`). A forráskódja: https://github.com/TeamAvitab/avitab/tree/v1.2.0 (lásd `FA_A320/plugins/Avitab/SOURCE.md`).

Lásd még: [`docs/licenc-es-szerzoi-jog.md`](docs/licenc-es-szerzoi-jog.md) a licencelés részletesebb hátteréhez.

## Eredeti verzió (Flightgear)

A gép a Flightgear A320 egy forkja. A Flightgear A320 itt található: https://github.com/legoboyvdlp/A320-family

## Fejlesztés

A részletes changelogért, az ismert hiányosságokért, a build/fejlesztési útmutatóért és a szimulátorban elvégzendő teszt-ellenőrzőlistáért lásd: [`docs/development-notes.md`](docs/development-notes.md) (angol nyelven).
