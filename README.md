# A320

![GitHub stars](https://shields.io/github/stars/lukaskoledic/A320-251N?style=for-the-badge)
![GitHub issues](https://shields.io/github/issues/lukaskoledic/A320-251N?style=for-the-badge)
![GitHub pull requests](https://shields.io/github/issues-pr/lukaskoledic/A320-251N?style=for-the-badge)
![Last commit](https://shields.io/github/last-commit/lukaskoledic/A320-251N?style=for-the-badge)
![Contributors](https://shields.io/github/contributors/lukaskoledic/A320-251N?style=for-the-badge)
![License](https://shields.io/github/license/lukaskoledic/A320-251N?style=for-the-badge)

This is a repository for the A320 for X-Plane 12.

## Installation

To install, download `A320-<version>.zip` from the project's **Releases** page, unpack it into your X-Plane `Aircraft` directory (it contains the `A320-251N` aircraft folder) and start X-Plane to fly.

**Put `A320-251N` directly in `Aircraft`** (`X-Plane 12/Aircraft/A320-251N`), not in a subfolder such as `Aircraft/Laminar Research`. The Airbus aural alerts are played from the default A330's sound bank, which the aircraft finds by a path relative to its own folder; one level deeper, X-Plane shows "Couldn't load the sound bank! ../../Laminar Research/Airbus A330-300/fmod/Master Bank.bank" and the aural alerts stay silent. The default A330 (`Aircraft/Laminar Research/Airbus A330-300`) must be installed.

**macOS:** the bundled AviTab plugin is not notarized by Apple, so macOS may block it ("Avitab.xpl" Not Opened, "Apple could not verify..."). Click **Done** (not Move to Trash), quit X-Plane and run once in Terminal, with your own X-Plane path:

```sh
xattr -dr com.apple.quarantine "/path/to/X-Plane 12/Aircraft/A320-251N"
```

This removes the download quarantine flag from the aircraft folder; the next time X-Plane starts, AviTab loads. (The XLua plugin is signed by Laminar Research and is not affected.)

**Cockpit tablets:** they run AviTab, which comes with the aircraft (`A320-251N`), so nothing else has to be installed. If you already have AviTab installed in `X-Plane 12/Resources/plugins`, X-Plane keeps using yours and skips the bundled copy (Log.txt notes that AviTab is already loaded); the tablets work either way.

**First flight from cold & dark:** the IRS only finish aligning once FROM/TO is entered on the MCDU INIT page (ALIGN flashes otherwise), and the nose wheel steers on yellow hydraulics, so start engine 2 first.

## About the aircraft

An Airbus A320neo for X-Plane 12: the airframe and 3D model are a fork of the free FlightGear A320, with the cockpit systems reworked around X-Plane 12's own default Airbus logic to behave like an A320 instead of the A330 it was adapted from. Free and open source (GPL v2).

## Credits

- **Airframe and 3D model**: the [FlightGear A320](https://github.com/legoboyvdlp/A320-family) project, by Josh Davidson, Jonathan Redpath and contributors (GPL v2; see `A320-251N` and `THANKS.md`). Also, thank you to Jude Kim (Heroes) for the L1 door vertex and UV mapping patch!
- **Original aircraft**: Maudic (original A320), adapted by Forray Zoltán (freeware A320-251N). This is a separate aircraft authored by Lukas Koledic.
- **Systems logic (XLua scripts) and instrument graphics**: these come from the default Airbus A330 that ships with X-Plane 12, by **Laminar Research**. They are used and modified here with Laminar Research's written permission, on condition that the aircraft stays free, stays open source, and credits Laminar Research for them (see `LAMINAR_PERMISSIONS.md`). Their copyright headers stay in the files. They follow the default A330's logic, which Laminar updates with the simulator.
- **Aural alerts**: played at runtime from the stock A330's own FMOD sound bank (`a320.snd` references `Laminar Research/Airbus A330-300/fmod/Master Bank.bank`; this requires that default aircraft to be installed). Nothing from it is copied into this repository.
- **Tablet app**: [AviTab](https://github.com/TeamAvitab/avitab) 1.2.0 by Folke Will and TeamAvitab, bundled unmodified in `A320-251N` under the GNU Affero General Public License v3 (full text in `A320-251N`, third-party libraries in `LICENSING.md`). Its source code: https://github.com/TeamAvitab/avitab/tree/v1.2.0 (see `A320-251N`).
- **Fonts and sounds**:
  - The ECAM font `ECAMFontRegular.ttf` by FlyByWire Simulations, https://github.com/flybywiresim/aircraft (GPL).
  - The overhead panel click "botaodepressao" by Amanda Santos, https://freesound.org/people/amandasantos/sounds/392148/ (CC0).
  - The redrawn panel legends use Roboto, https://github.com/googlefonts/roboto (Apache License 2.0).
- **Trademarks**: Airbus, A320 and the airline names and liveries belong to their owners. This is a free simulator add-on, not affiliated with or endorsed by them.
- This project is free and open source under the GNU GPL v2 and may not be sold.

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

This is a separate aircraft authored by Lukas Koledic. Upstream credits: Maudic (original aircraft), Forray Zoltán (adaptation), Laminar Research A330 assets (used under written permission).

## Contributors wanted

We're also looking for collaborators! If you're into X-Plane 12, Lua/XLua scripting, Airbus systems or 3D modelling and want to help improve this free, open-source A320, feel free to reach out or open an issue/MR on this or Zoltan's GitLab repo to support our ongoing efforts!
