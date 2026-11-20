# A320

This is a repository for the A320 for X-Plane 12.

*Magyar verzió: [`README.hu.md`](README.hu.md).*

## Installation

To install, download `A320-<version>.zip` from the project's **Releases** page, unpack it into your X-Plane `Aircraft` directory (it contains the `FA_A320` aircraft folder) and start X-Plane to fly.

## About the aircraft

An Airbus A320neo for X-Plane 12: the airframe and 3D model are a fork of the free FlightGear A320, with the cockpit systems reworked around X-Plane 12's own default Airbus logic to behave like an A320 instead of the A330 it was adapted from. Free and open source (GPL v2).

## Credits

- **Airframe and 3D model**: the [FlightGear A320](https://github.com/legoboyvdlp/A320-family) project, by Josh Davidson, Jonathan Redpath and contributors (GPL v2; see `FA_A320/README.copyright.md` and `THANKS.md`).
- **Systems logic (XLua scripts) and instrument graphics**: these come from the default Airbus A330 that ships with X-Plane 12, by **Laminar Research**. They are used and modified here with Laminar Research's permission, on condition that the aircraft stays free, stays open source, and credits Laminar Research for them, as this section does.
- **Aural alerts**: played at runtime from the stock A330's own FMOD sound bank (`A320.snd` references `Laminar Research/Airbus A330-300/fmod/Master Bank.bank`; this requires that default aircraft to be installed). Nothing from it is copied into this repository.

See also [`docs/licenc-es-szerzoi-jog.md`](docs/licenc-es-szerzoi-jog.md) (Hungarian) for the fuller licensing background.

## Original version (Flightgear)

It's a fork of the A320 from Flightgear. You can find the Flightgear A320 at: https://github.com/legoboyvdlp/A320-family

## Development

For the detailed change log, known caveats, build/development instructions and the in-simulator testing checklist, see [`docs/development-notes.md`](docs/development-notes.md).

## Contributors wanted

We're also looking for collaborators! If you're into X-Plane 12, Lua/XLua scripting, Airbus systems or 3D modelling and want to help improve this free, open-source A320, feel free to reach out or open an issue/MR on the GitLab repo.
