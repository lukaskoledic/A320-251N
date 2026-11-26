# A320 cold & dark start-up

A short flow from cold & dark to taxi, for this aircraft. It covers the points where it behaves like the real A320 and differs from simpler add-ons: the IRS alignment needs a position, and the nose wheel steering needs yellow hydraulics. It is not an Airbus procedure. Use it for simulation only.

## 1. Power

- **BAT 1** and **BAT 2**: ON (overhead ELEC panel).
- **EXT PWR** (if a ground power unit is connected): ON.
- Or start the **APU**: APU MASTER SW ON, then APU START. When AVAIL shows: **APU GEN** ON and **APU BLEED** ON.

## 2. ADIRS alignment

- **IR 1, IR 2, IR 3** mode selectors: **NAV**. ON BAT lights for a few seconds, then ALIGN stays on.
- The alignment takes 5 minutes at the equator and up to 10 minutes from 60° latitude.
- **The IRS need the aircraft's position.** Enter the departure and destination airports on the MCDU **INIT** page, in the FROM/TO field (for example `LHBP/LOWW`). This gives the IRS their position, as the FMGC does on the A320.
  - Without it the alignment does not finish.
  - After 10 minutes without a position, **ALIGN flashes**.
  - If the aircraft moves faster than about 2 kt during a NAV alignment, ALIGN also flashes. Then set the selector to OFF and back to NAV to restart.
- When the alignment is done, ALIGN goes out and the PFD / ND show attitude and heading.

## 3. MCDU and FCU

- **INIT**: FROM/TO (see above), FLT NBR, CRZ FL / TEMP. **F-PLN**: departure runway, SID, route.
- **PERF TAKE OFF**: V1, VR, V2, FLAPS / THS, FLEX TO TEMP if used.
- **INIT B / FUEL PRED**: leave the ZFW empty. X-Plane's built-in Airbus MCDU only takes an A330 ZFW (about 129 .. 242 t) and refuses an A320 one, and an entered value cannot be cleared until the aircraft is reloaded. Without a ZFW the aircraft uses its real mass for the speeds.
- **FCU**: both **FD** ON, baro set, initial altitude set.

## 4. Before start

- Doors closed, **BEACON** ON, **SEAT BELTS** ON.
- **PARKING BRAKE** ON.
- **APU BLEED** ON (air for the engine start).
- **A/SKID & N/W STRG**: ON.

## 5. Engine start

- **ENG MODE** selector: **IGN/START**.
- **ENG 2 MASTER** ON first. Engine 2 drives the **yellow** hydraulic system, which powers the **nose wheel steering** and the brakes. Wait until it is stabilised.
- **ENG 1 MASTER** ON.
- **ENG MODE**: NORM.
- About the PTU: as on the A320, it is inhibited during the first engine start, on the ground with the parking brake set and only one engine running. With only engine 1 running and the parking brake set, the yellow system has no pressure and **the nose wheel does not steer**. It steers again once engine 2 runs or the parking brake is released and the PTU runs.

## 6. After start

- **APU BLEED** OFF, and **APU** off when no longer needed.
- Flaps for take-off, pitch trim, spoilers ARM.
- **T.O CONFIG** test: press the button on the ECAM control panel; T.O CONFIG NORMAL should show.

## 7. Taxi

- Steering with the **tiller**: drag the hand wheel beside the seat, use the mouse wheel over it, or assign a joystick axis to X-Plane's **"Nosewheel tiller"**. Full ±75° up to 20 kt, then weaker, to nothing at 150 kt.
- The **rudder pedals** steer up to ±6°. Hold **PEDALS DISC** on the tiller for the flight control check.
- No spare axis for a tiller: bind a key to `laminar/A333/controls/rudder_tiller_toggle`, so that the rudder axis also works as the tiller.
