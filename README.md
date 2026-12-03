# A320

This is a repository for the A320 for X-Plane 12.

*Magyar verzió: [`README.hu.md`](README.hu.md).*

## Installation

To install, download `A320-<version>.zip` from the project's **Releases** page, unpack it into your X-Plane `Aircraft` directory (it contains the `FA_A320` aircraft folder) and start X-Plane to fly.

**Put `FA_A320` directly in `Aircraft`** (`X-Plane 12/Aircraft/FA_A320`), not in a subfolder such as `Aircraft/Laminar Research`. The Airbus aural alerts are played from the default A330's sound bank, which the aircraft finds by a path relative to its own folder; one level deeper, X-Plane shows "Couldn't load the sound bank! ../../Laminar Research/Airbus A330-300/fmod/Master Bank.bank" and the aural alerts stay silent. The default A330 (`Aircraft/Laminar Research/Airbus A330-300`) must be installed.

**macOS:** the bundled AviTab plugin is not notarized by Apple, so macOS may block it ("Avitab.xpl" Not Opened, "Apple could not verify..."). Click **Done** (not Move to Trash), quit X-Plane and run once in Terminal, with your own X-Plane path:

```sh
xattr -dr com.apple.quarantine "/path/to/X-Plane 12/Aircraft/FA_A320"
```

This removes the download quarantine flag from the aircraft folder; the next time X-Plane starts, AviTab loads. (The XLua plugin is signed by Laminar Research and is not affected.)

**Cockpit tablets:** they run AviTab, which comes with the aircraft (`FA_A320/plugins/Avitab`), so nothing else has to be installed. If you already have AviTab installed in `X-Plane 12/Resources/plugins`, X-Plane keeps using yours and skips the bundled copy (Log.txt notes that AviTab is already loaded); the tablets work either way.

**First flight from cold & dark:** see [`docs/startup-checklist.md`](docs/startup-checklist.md). In short: the IRS only finish aligning once FROM/TO is entered on the MCDU INIT page (ALIGN flashes otherwise), and the nose wheel steers on yellow hydraulics, so start engine 2 first.

## About the aircraft

An Airbus A320neo for X-Plane 12: the airframe and 3D model are a fork of the free FlightGear A320, with the cockpit systems reworked around X-Plane 12's own default Airbus logic to behave like an A320 instead of the A330 it was adapted from. Free and open source (GPL v2).

## Credits

- **Airframe and 3D model**: the [FlightGear A320](https://github.com/legoboyvdlp/A320-family) project, by Josh Davidson, Jonathan Redpath and contributors (GPL v2; see `FA_A320/README.copyright.md` and `THANKS.md`).
- **Systems logic (XLua scripts) and instrument graphics**: these come from the default Airbus A330 that ships with X-Plane 12, by **Laminar Research**. They are used and modified here with Laminar Research's permission, on condition that the aircraft stays free, stays open source, and credits Laminar Research for them, as this section does (see [`docs/laminar-permission.md`](docs/laminar-permission.md) for the permission itself). Their copyright headers stay in the files. They follow the default A330's logic, which Laminar updates with the simulator.
- **Aural alerts**: played at runtime from the stock A330's own FMOD sound bank (`A320.snd` references `Laminar Research/Airbus A330-300/fmod/Master Bank.bank`; this requires that default aircraft to be installed). Nothing from it is copied into this repository.
- **Tablet app**: [AviTab](https://github.com/TeamAvitab/avitab) 1.2.0 by Folke Will and TeamAvitab, bundled unmodified in `FA_A320/plugins/Avitab` under the GNU Affero General Public License v3 (full text in `FA_A320/plugins/Avitab/LICENSE`, third-party libraries in `LICENSING.md`). Its source code: https://github.com/TeamAvitab/avitab/tree/v1.2.0 (see `FA_A320/plugins/Avitab/SOURCE.md`).
- **Fonts and sounds**:
  - The ECAM font `ECAMFontRegular.ttf` by FlyByWire Simulations, https://github.com/flybywiresim/aircraft (GPL).
  - The overhead panel click "botaodepressao" by Amanda Santos, https://freesound.org/people/amandasantos/sounds/392148/ (CC0).
  - The redrawn panel legends use Roboto, https://github.com/googlefonts/roboto (Apache License 2.0).
- **Trademarks**: Airbus, A320 and the airline names and liveries belong to their owners. This is a free simulator add-on, not affiliated with or endorsed by them.
- This project is free and open source under the GNU GPL v2 and may not be sold.

See also [`docs/licenc-es-szerzoi-jog.md`](docs/licenc-es-szerzoi-jog.md) (Hungarian) for the fuller licensing background.

### References

The systems were matched to the real A320 from public documentation, mainly:

- FlyByWire Simulations A32NX documentation (flight deck panels, flight guidance, autoland): https://docs.flybywiresim.com/pilots-corner/a32nx/
- Airbus Safety First, "The Take-Off Securing Function" (T.O CONFIG / take-off data checks): https://safetyfirst.airbus.com/app/themes/mh_newsdesk/documents/archives/the-take-off-securing-function.pdf
- Airbus Safety First, "A Focus on the Landing Flare": https://safetyfirst.airbus.com
- A320 maintenance panel (50VU) descriptions: https://www.aviationhunt.com/a320-maintenance-panel/

These are not Airbus operational documents; the aircraft is for simulation only.

## Original version (Flightgear)

It's a fork of the A320 from Flightgear. You can find the Flightgear A320 at: https://github.com/legoboyvdlp/A320-family

## Development

For the detailed change log, known caveats, build/development instructions and the in-simulator testing checklist, see [`docs/development-notes.md`](docs/development-notes.md).

## Contributors wanted

We're also looking for collaborators! If you're into X-Plane 12, Lua/XLua scripting, Airbus systems or 3D modelling and want to help improve this free, open-source A320, feel free to reach out or open an issue/MR on the GitLab repo.
