# Boominator — Build Sheet (2026 rebuild)

*Updated 2026-12-30.*

**Status:** the new boards are mounted in the box and confirmed working. LED Switch Board V4 is the latest design and replaces the V3 board, which was built and tested first.

This rebuild makes four changes:
- **Power switching:** the relay-based power switching is replaced by a diode-OR, with an ideal diode on the battery side.
- **One board fewer:** the Charger Board is merged into the Power Board.
- **Mains safety:** the 230 V board's 0.19 mm LIVE clearance is fixed.
- **Battery waste:** battery-mode losses in the electronics drop to about 0.15 % of the amp's power, plus 80 µA standby.
- **AirTag adapter:** the relay and unknown converter are replaced by your own TP4056 charger module and a 1.6 µA regulator. The AirTag always runs from its own 16340 cell.

There are five new boards. The Arylic LED Switch Board and the Charger LED board stay as they are.

```
easyeda/                        original EasyEDA exports of the old boards (last designed versions, for reference;
                                230V Distribution V3, LED Switch Board V3 and Power Switching V11
                                were never manufactured)
hardware/power-board/           Power Board V1        (replaces Power Switching + Charger Board)
hardware/230v-distribution/     230V Distribution V3
hardware/led-switch-external/   LED Switch Board V4   (hatch light board; V3 kept in hardware/archive/)
hardware/fuse-board/            Fuse Board V4
hardware/airtag-adapter/        AirTag Battery Adapter V2
scripts/fab.sh                  checks the boards and builds the JLCPCB files into fab/
prints/multi-fuse-holder.stl    spare-fuse holder (4× 5×20 + 3× ATO), PETG; source in Fusion: Boominator → Brackets & Cases → Multi Fuse Holder
prints/led-switch-bracket.stl   mount for LED Switch Board V4 (3× M3 heat-set inserts, Ø3.9 mm), PETG; source in Fusion: Boominator → Brackets & Cases → LED Switch Board
```

---

## 1. Power flow at a glance

```
 IEC inlet (T3.15A)  ─► 230V Distribution ─┬─► Mean Well LRS-100-24 ── 24 V ──► TB1 ──[D1 Schottky]──┐
                                          │                              │                        │
                                          │                              └─► K1 coil (relay on     │
                                          │                                  while mains present)  │
                                          └─► LiFePO4 charger (2 A) ──► TB8 ──[K1 contact]──┐      │
                                                                                            ▼      ▼
 Battery + ─► Fuse Board (10 A) ─► TB2 ═══ BAT+ ═══[Q1 + U2 ideal diode, ~20 mV]═══════► BUS (amp supply)
                                                                                            │
                                         ┌──────────────────────────────────────────────────┤
                                         ▼                                                  ▼
                       TB7 LED STRIP ─► External LED board            TB6 ON/OFF switch ─► VCC ─┬─► TB4 Amp
                       (lit only while the hatch is open)                                      └─► U1 5 V ─► TB3
```

- **On mains:** BUS is about 23.5 V from the PSU. The ideal diode blocks the battery, and K1 connects the charger to the battery, so it charges while the amp plays.
- **Unplugging:** as the PSU voltage falls below the battery's, the ideal diode takes over within microseconds, with no gap and no relay involved.
- **On battery:** BUS is battery minus ~20 mV, and nothing on the boards draws meaningful current.

---

## 2. What changes, board by board

| Board | Change | Why |
|---|---|---|
| **Power Board V1** (new; replaces Power Switching + Charger Board) | Diode-OR instead of relays. PSU through a Schottky (MBR2045CT); battery through an ideal diode (LM74700 + MOSFET). Charger relay only connects the charger to the battery. 470 µF bulk cap. Flyback diode on the relay coil. Charger terminal on the top edge. | The old relays left the amp unpowered or browning out for seconds on every plug/unplug. The switchover now has no gap, the battery charges while playing on mains, and there is one board fewer. |
| **230V Distribution V3** | LIVE on the top layer; NEUTRAL and EARTH on the bottom, each in its own lane. Milled slots between neighbouring pins. Plain (non-plated) mounting holes. Same terminals and pin order. | LIVE ran 0.19 mm from the NEUTRAL and EARTH pins. The new board has at least 2.5 mm surface distance, checked by DRC. |
| **LED Switch Board V4** (external) | Hatch switch cuts the board's power input. 12 V relay behind a 12–13 V Zener + 1N4148. Flyback diode on the coil. Strip overvoltage cut-off (V4). Board 19 mm wider, POWER IN and SWITCH on the right edge. | No draw with the hatch closed, no relay current on battery, no more upside-down mounting, and the 12 V strip can never see 24 V. |
| **Fuse Board V4** | Solid copper on both layers, no copper near the mounting holes. Mounted at the battery + terminal, 10 A fuse. | The old fuse only protected the Power Switching side. Battery, charger and cables were unfused. |
| **AirTag Battery Adapter V2** | Relay and AliExpress converter removed. Your TP4056 charger V2 module (plug-in) charges the 16340 from the 5 V at ~360 mA. The AirTag always runs from the cell through an MCP1700 3.3 V regulator (1.6 µA). Same outline, mounting holes, AirTag-holder holes and terminal positions. | The relay coil drew ~0.3 W the whole time the boombox was on (also on battery), and switching between 5 V and the cell gave the AirTag a short dropout. The off-the-shelf TP4056 module charged the small cell at 1 A, right at the 5 V regulator's limit. |
| LED Switch Board (Arylic) | Unchanged | Pass-through only; nothing to improve. |
| Charger LED board | Unchanged | Works as before (see §10). |

Every terminal is in its original position and orientation, so existing wiring lands in the same places. The **Charger Board is retired**: its relay and connections now live on the Power Board.

---

## 3. Board details

### Power Board V1 — `hardware/power-board/`
- **PSU path:** TB1 → **D1** MBR2045CT → BUS. D1 lies flat, its tab screwed to the BUS copper, which is its heatsink. The drop is ~0.5 V, but only on mains, where losses don't matter.
- **Battery path:** TB2 → **Q1** (IRLB8721, TO-220 N-MOSFET, standing upright, no heatsink needed) → BUS, controlled by **U2** LM74700 as an ideal diode. The drop is ~20 mV. U2 also blocks reverse current, so the PSU can never push into the battery.
- **Charger:** **K1** G2RL-1-E DC24 has its coil on the PSU's 24 V. It connects TB8 CHARGER to the battery only while mains is present. The battery stays connected to BUS at all times.
- **Switched outputs:** BUS → TB6 ON/OFF switch (IN+ → OUT+) → VCC → TB4 amp, and **U1** K7805M → TB3 5 V OUT.
- **TB7 LED STRIP** is fed from BUS, before the switch, so the hatch light works with the boombox off.
- **Size:** same 50 × 74 mm outline and 4 mounting holes as Power Switching V10.
- **Charger terminal:** the new TB8 is on the **top edge**. This works because the board sits raised above the amp's frame.

### 230V Distribution V3 — `hardware/230v-distribution/`
- **Unchanged:** the 25 × 90 mm outline, mounting holes, cable-tie slots, terminals and pin order. The plug and wires don't change.
- **Layers:** LIVE runs on the top layer, NEUTRAL and EARTH on the bottom, so no track passes another net's pin.
- **Slots:** 1 mm milled slots sit between neighbouring L/N/G pins. A KiCad rule enforces 2.5 mm creepage; it flags 2.4 mm with a slot removed, and passes with them.
- **Charger:** stays L+N only, since it's double insulated. The PSU (Class I) keeps its earth.

### LED Switch Board V4 (external) — `hardware/led-switch-external/`

V4 = V3 plus a strip overvoltage cut-off. V3 (built and tested 2026-12-28) is kept in `hardware/archive/led-switch-external-v3/`. The V3 flaw: with the relay off, the strip hangs straight on the input, so on mains it got 24 V for the relay's switch-over time (≤7 ms) every time the hatch opened, and up to ~22 V while the PSU ramped up when mains came back with the hatch open. A current-limited bench test held ~21 V on it and killed one LED.

- **Hatch switch on the input:** the switch's COM and NO wires go to the same terminals as before. With the hatch closed the board is completely unpowered (the old board drew ~11 mA permanently).
- **Automatic 12 V:**
  - On mains (24 V), the relay pulls in and the strip runs from the 12 V regulator.
  - On battery (~13 V), the relay stays off and the strip runs straight from the battery, with no regulator loss.
- **Relay coil:** a G5V-2 **DC12** behind a 12 V Zener (DZ1, BZX85C12 from stock; a 13 V 1N4743A is slightly better) + 1N4148 (D3).
  - On 24 V the coil gets ~10.7–11.9 V with the 12 V Zener (~9.6–10.3 V with 13 V); it pulls in at 9 V.
  - On battery it gets almost nothing: ~2–5 mA with the 12 V Zener (~0–2 mA with 13 V), and only while the hatch is open.
- **Flyback diode** (D1) across the coil. The old board had none.
- **Regulator:** R-78E12-0.5, reused from the old board (it already ran the strip). The R-78E12-1.0 is a drop-in upgrade if the strip grows past 0.5 A.
- **Strip current:** up to 0.5 A (6 W) on mains with the -0.5 regulator, 1 A with the -1.0. On battery the relay contacts limit it to 2 A.
- **Strip cut-off (V4):** Q1 (IRLZ44N) switches the strip's minus lead.
  - Its gate is fed from the strip supply through R2/R3 (10k/10k) with C3 (10 µF), so the strip turns on ~45 ms after power appears, long after the relay has switched.
  - Q2 (2N3904) with DZ2 (1N4743A) behind R4/R5 (2k/7.5k) pulls the gate low within ~1 ms whenever the strip supply is above ~16–17 V. The battery tops out at ~14.6 V; the PSU is 24 V.
  - Result: the strip only ever gets the regulated 12 V or the battery. It costs ~2 mA on battery, only while the hatch is open.
  - **TB2 LED STRIP −** is now switched, not ground: the strip's minus wire must go only to TB2, never to chassis or any other ground.
- **Size and mounting:** 61 × 40 mm (V3: 42 × 40), needing a new mount. Three M3 holes, measured from the top-left corner with the board text-up: (4.45, 4.48) and (4.45, 35.56) on the left as before, plus one at (52.5, 17.0) between the two right-hand terminal blocks. No tracks within 3.6 mm of the middle hole, so a screw head can't press on one.
- **Terminals:** POWER IN and SWITCH moved to the right edge, wires entering from the right (POWER IN top, SWITCH below). LED STRIP stays on the left. Mount text-up.

### Fuse Board V4 — `hardware/fuse-board/`
- **Same parts and positions:** connectors (TM44007) and fuse holder (Keystone 3557-10), with the footprints copied from the old board.
- **Copper:** each side of the fuse is a solid copper area on both layers. There is no copper within 3.5 mm of the mounting holes.
- **Mount it right at the battery + terminal**, so every cable after it is protected.

### AirTag Battery Adapter V2 — `hardware/airtag-adapter/`
- **5V IN** (J1, 3.5 mm pluggable, same spot) comes from the Power Board's 5 V OUT, so it's live only while the boombox is switched on (mains or battery). D1 (1N4002) across the input protects against reverse polarity; the K7805M limits the current into it.
- **M1** is your plug-in **TP4056 charger V2** module (TP4056 + XB5353A protection) ([TP4056-Charger](https://github.com/Kostecki/TP4056-Charger)), on a 1×4 + 1×2 female header socket. It charges the 16340 whenever 5 V is there. Its LED outputs (R−, G−) are not used.
- **Charge current:** fit **3.3 kΩ** as the module's through-hole PROG resistor (~360 mA, about 0.5 C for a 16340). The 1.2 kΩ (1 A) from the spinning platform is too much for this cell and for the 1 A 5 V regulator.
- **U1 MCP1700-3302E/TO** (TO-92, through-hole) makes 3.3 V for the AirTag from the cell, after the module's protection. It draws 1.6 µA itself, has 10 µF on input and output (C1, C2), and passes the cell voltage straight through once the cell is below ~3.4 V. That's fine: an AirTag runs on a coin cell down to ~2.2 V, and the protection IC cuts off around 2.5 V.
- **No changeover any more:** the AirTag never switches supplies, so there's no dropout and no relay coil current.
- **Battery cost:** a full recharge of a flat 16340 takes ~2.6 Wh, about 2 % of the LiFePO4. Topping up normal AirTag use is a few hundredths of a Wh, so charging whenever the boombox is on is the right call.
- **Same mechanics:** 108 × 40 mm outline, 4 M3 mounting holes, the 4 AirTag-holder holes and both terminals in the original positions.

---

## 4. Battery-mode efficiency

| Where | Old boards | New boards |
|---|---|---|
| Battery → amp path | relay contact, ~0 V drop | ideal diode, ~20 mV ≈ 0.15 % (~10 mW at 8 W) |
| External LED board, boombox off, hatch closed | ~11 mA (relay coil, permanent) | 0 |
| External LED board relay coil, hatch open, on battery | ~11 mA | ~2–5 mA (12 V Zener), ~0–2 mA (13 V) |
| Power Board relay coil | only on mains | only on mains |
| Ideal diode controller (U2) | — | 80 µA ≈ 2 mAh/day, below the battery's self-discharge |
| AirTag adapter relay coil, boombox on | ~60 mA at 5 V (~0.3 W) | 0 |
| **Total standby, everything off** | **~11 mA (~0.26 Ah/day)** | **~0.08 mA** |

Anything not listed is only powered on mains, or only while the boombox is switched on (the 5 V regulator, and the AirTag adapter's charger). With the boombox off, the AirTag runs from its own 16340 and takes nothing from the LiFePO4.

---

## 5. Shopping list

**Reuse:** most parts can come off the old boards: terminal blocks, the G2RL relay (from the Charger Board), K7805M, 10 µF caps, the fuse holder and the TM44007 connectors.

**Sourcing:** LCSC part numbers are given where known. The new SMD parts are hand-solderable and sold on eBay/AliExpress, but marketplace ICs can be fake; LCSC is the safe source.

### New parts — have / buy
**Buy** = not in stock, order it (7 parts, one LCSC order: see the LCSC column). **Have** = in stock or reused from the old boards.

| Status | Part | Qty | For | Notes / source |
|---|---|---|---|---|
| **Buy** | LM74700QDBVRQ1 (SOT-23-6) | 1 (+2 spare) | Power Board U2 | LCSC **C2941042** (genuine TI; avoid the Tokmas clone C7589230) |
| Have | IRLB8721 (N-MOSFET, TO-220, 30 V, 8.7 mΩ) | 1 | Power Board Q1 | From stock. Stands upright, ~19 mm tall. Pinout G-D-S (pin 1 = gate, tab = drain). |
| **Buy** | MBR2045CT (TO-220, dual Schottky, common cathode) | 1 | Power Board D1 | LCSC **C260273** (TO-220AB, 45 V). Any TO-220 3-pin common-cathode Schottky ≥40 V ≥10 A works (MBR2060CT, MBR3045CT, STPS20L45CT…) |
| **Buy** | 470 µF 35 V electrolytic, 8 mm dia, 3.5 mm pitch, low-ESR | 1 | Power Board C3 | LCSC **C178716** (Panasonic EEU-FR1V471**L**, 3.5 mm pitch; not the …LB, which is 5 mm). 330–1000 µF OK if ≥35 V and 8 mm diameter |
| Have | 100 nF 50 V ceramic, through-hole, 5.0 mm lead spacing | 1 | Power Board C4 | From stock: the yellow 0.1 µF fits directly; a 2.54 mm one (e.g. LCSC C5632430) can be bent out to fit |
| **Buy** | Omron G5V-2 **DC12** | 1 | LED board K1 | LCSC **C28089** (the DC24 in stock won't pull in) |
| **Buy** | 1N4743A 13 V Zener, DO-41 (or BZX85C12 from stock) | 1 | LED board DZ1 | BZX85C12 from stock works; the **1N4743A (13 V, LCSC C42036258)** is ordered and preferred: it cuts battery-mode coil current from ~2–5 mA to ~0–2 mA (hatch open only). **Not** BZX85C15: the relay wouldn't pull in on 24 V. |
| **Buy** | T3.15A H 250V fuse, 5×20 mm, ceramic (time-lag, high breaking capacity) | 1 (+1 spare) | IEC inlet fuse drawer | LCSC **C142723** (Littelfuse 0215 3.15 MXP, time-lag ceramic). Replaces the current F10AL250 (measured 19 mm, so 5×20 fits). |
| Have | 1N4148 | 2 | LED board D1 (flyback), D3 (series) | From stock (DO-35 glass; 1N5819s don't fit these 0.8 mm holes) |
| Have | 10 A ATO/ATC blade fuse | 1 (+spares) | Fuse Board | From stock; standard-size car blade fuse, not mini |
| Have | R-78E12-0.5 (RECOM, SIP3) | 1 | LED board U1 | Reused; it already ran the strip on mains. R-78E12-1.0 is a drop-in upgrade if the strip ever grows past 0.5 A. |
| Have | 1N5819 | 1 | Power Board D2 (relay flyback) | From stock |
| Have | G2RL-1-E DC24, K7805M-1000 | 1 each | Power Board K1, U1 | From stock / the old boards |
| Have | 10 µF 50 V radial MLCC (CD1H106) | 4 | C1, C2 on both boards | From stock |
| Have | 3 mm red LED, 47 kΩ ¼ W (sets LED brightness; 10 kΩ was too bright) | 1 each | LED board LED1, R1 | From stock |
| Have | Terminal blocks (incl. one extra KF127 2-pin for CHARGER IN) | all | All boards | From stock; the retired Charger Board frees three KF127s |
| Have | TM44007 ×2, Keystone 3557-10, M3 screws/nuts, thermal paste | — | Fuse Board, D1 mounting | From stock |
| **Buy** | MCP1700-3302E/TO (3.3 V LDO, 1.6 µA, TO-92) | 1 (+1 spare) | AirTag adapter U1 | LCSC **C511277** (genuine Microchip) |
| Have | TP4056 charger V2 module + 3.3 kΩ ¼ W resistor (PROG) | 1 | AirTag adapter M1 | Spare from the spinning platform; swap its PROG resistor to 3.3 kΩ |
| Have | 2.54 mm female headers 1×4 + 1×2 | 1 each | AirTag adapter M1 socket | From stock (same as on the spinning platform board) |
| Have | 16340 holder + cell, 15EDGVC 2-pin, KF350 2-pin, 1N4002 | 1 each | AirTag adapter BAT1, J1, J2, D1 | Reused from the V1 adapter |
| Have | 10 µF 50 V radial MLCC | 2 | AirTag adapter C1, C2 | From stock (any 1–22 µF ceramic, 5 mm pitch) |

### Full parts list per board (reference designators match the KiCad files)
Soldering checklist (collect everything, then per board): `BOM.md`.

**Power Board V1:**
- TB1 PSU IN, TB2 BATTERY, TB4 VCC OUT, TB5 AUX GND, TB8 CHARGER: KF127-5.0-2P.
- TB3 5V OUT and TB7 LED STRIP: 3.5 mm pluggable 2-pin (15EDGRC-3.5).
- TB6 ON/OFF SWITCH: 5.08 mm pluggable 4-pin (KF2EDGRC-5.08).
- K1 G2RL-1-E DC24 · D1 MBR2045CT · D2 1N5819 (any 1N400x also fits) · Q1 IRLB8721 · U2 LM74700 · U1 K7805M-1000.
- C1, C2 10 µF 50 V (5 mm) · C3 470 µF 35 V · C4 100 nF (through-hole, 5 mm).

**230V Distribution V3:** TB1 MAINS IN, 5.08 mm pluggable 3-pin (2EDGRC) · TB2 CHARGER, KF127 2-pin · TB3 PSU, KF127 3-pin.

**LED Switch Board V4:**
- TB3 POWER IN and TB2 LED STRIP: KF127 2-pin · TB1 SWITCH (COM/NO/NC): KF127 3-pin.
- K1 G5V-2 DC12 · DZ1 BZX85C12 (or 1N4743A) · D1, D3 1N4148 · U1 R-78E12-0.5 (or -1.0).
- C1 10 µF 50 V · C2 10 µF 25 V · LED1 3 mm red · R1 47 kΩ (LED brightness).
- Strip cut-off (V4): Q1 IRLZ44N · Q2 2N3904 · DZ2 1N4743A · R2, R3, R6 10 kΩ · R4 2 kΩ · R5 7.5 kΩ · C3 10 µF 50 V.

**Fuse Board V4:** CN1, CN2 TM44007 · F1 Keystone 3557-10 · 10 A blade fuse.

**AirTag Battery Adapter V2:**
- J1 5V IN: 3.5 mm pluggable 2-pin vertical (15EDGVC) · J2 AIRTAG: 3.5 mm screw terminal 2-pin (KF350).
- M1 TP4056 charger V2 (PROG 3.3 kΩ) on 1×4 + 1×2 female headers · BAT1 16340 holder + cell.
- U1 MCP1700-3302E/TO · C1, C2 10 µF 50 V · D1 1N4002.

---

## 6. Ordering the PCBs

Build the order files first (this also runs ERC and DRC on every board):

```sh
KICAD_CLI=/Applications/KiCad/KiCad.app/Contents/MacOS/kicad-cli scripts/fab.sh
```

Upload all five `fab/<board>-gerbers.zip` to JLCPCB in **one order**, each as its own item. Each zip holds the copper, mask, silkscreen and outline layers plus the drill files.

**Combine with the LCSC parts order:** use the same shipping address, currency and account on both orders (the JLC address can't be changed after checkout), then email support@lcsc.com both order numbers and ask them to combine the shipment. It has to happen before LCSC packs the parts, so place both orders the same day. LCSC only combines with one JLC order.

| Setting | Value |
|---|---|
| Layers | 2 |
| Thickness | 1.6 mm |
| Copper | 1 oz (2 oz optional for Power Board and Fuse Board) |
| Surface finish | HASL lead-free (exposed copper under D1 gets tinned, good for heat transfer) |
| Assembly | none, all hand-soldered |

The milled slots on the 230V board are drawn on the outline layer. JLC picks them up automatically; check they show in the preview.

---

## 7. Wiring changes in the box

1. **Remove the Charger Board.** Its spot is now free.
2. **Fuse Board → battery.** Mount it right at the battery + terminal. Battery + → CN1, CN2 → Power Board **TB2 BATTERY**. Keep the battery → fuse lead short, 1.5 mm² or heavier.
3. **Charger output → Power Board TB8 CHARGER** (top edge, + and − marked). ~25 cm run, 2 A, 0.75 mm² is fine.
4. **Delete the 24 V trigger wire.** The relay now gets 24 V on the board itself.
5. **Everything else is unchanged:** PSU → TB1, ON/OFF switch → TB6, amp → TB4, AUX GND, 5 V OUT, LED strip → External board POWER IN, hatch switch (COM/NO) → External board SWITCH, LED strip → External board LED STRIP. With LED Switch Board V4, POWER IN and SWITCH sit on the board's right edge (V3: POWER IN on top), so those wires may need a little extra length; the strip's minus wire goes only to LED STRIP −.

Every terminal is labelled on the silkscreen with its function and pin names (e.g. PSU 24V IN +/−, CHARGER IN, ON/OFF SWITCH OUT/GND/GND/IN, SWITCH COM/NO/NC, L/N/G on the 230V board), so wiring can be checked against the board itself.
6. **230V board:** wires and plug are unchanged.
7. **AirTag adapter:** same wiring as V1. Power Board TB3 5V OUT → J1 5V IN, AirTag → J2 AIRTAG (+ and − marked).

---

## 8. Assembly notes

1. **The one SMD part first (Power Board U2, SOT-23-6):** use flux and a fine tip, tack one corner pin, check alignment, then solder the rest. Pin 1 goes to the silkscreen dot. Everything else is through-hole.
2. **D1 (TO-220, laid flat):**
   1. Bend the legs.
   2. Apply a thin smear of thermal paste.
   3. Screw it down with an M3 screw + nut.
   4. *Then* solder the legs.

   The tab is live (it's the amp supply), so keep metal parts and wires away from it.
3. **Through-hole, lowest parts first:** diodes and resistors, caps, relays, regulators, terminals last.
4. **Polarity checks:**
   - D2/D1/D3: the band (cathode) goes on the marked side.
   - DZ1 and D3 on the LED board stand upright. The body sits on the square pad (cathode/band down); the anode lead loops over to the round pad.
   - C3: the stripe (−) goes away from the + mark.
   - LED1: the flat side/short leg goes to the square pad (cathode).
5. **AirTag adapter:** change the TP4056 module's PROG resistor to 3.3 kΩ before plugging it in. U1's flat face goes towards the matching flat side of the silkscreen outline (GND pin on the square pad). Fit the cell + to the + mark.
6. **Relay pinout:** before fitting K1 (G2RL), beep it out. With no power, pin 11 (COM) should have continuity to pin 12 (NC); on the part these are the middle and the coil-side contact rows.

---

## 9. First power-up

Use a bench supply with a current limit if you have one (13 V / 0.5 A for "battery", 24 V / 1 A for "PSU"). Don't connect the amp until step 5.

1. **Unpowered:** measure for shorts between BAT+, BUS, VCC, +24V, +5V and GND on the Power Board. All should read open (C3 charges briefly).
2. **Battery only (TB2), switch off:**
   - BUS should read battery − ~0.02 V. If it reads **~0.4 V below battery**, only the MOSFET's internal diode is conducting: check U2 and C4 soldering, and that Q1 is fitted with its tab towards the battery terminal.
   - Supply current should be ~0.1 mA.
   - Switch on: VCC = BUS, TB3 = 5.0 V.
3. **Add the PSU (TB1):**
   - BUS rises to ~23.5 V and K1 clicks.
   - With a battery on TB2, battery current should drop to ~0 (or go negative if the charger is connected).
   - **Pull mains:** BUS should fall smoothly to battery voltage, with no dropout and no click until K1 releases.
4. **External LED board:**
   - Hatch closed: it draws 0.
   - Hatch open on mains: LED1 lights and the strip gets 12 V.
   - Hatch open on battery: the strip gets battery voltage and the relay stays off. The coil should read 0 V.
   - V4 cut-off on the bench (strip connected, supply ≥1 A): set 18 V and switch on: the strip stays dark and the relay stays off. 13 V: the strip lights after ~0.05 s. 24 V stepped on: relay clicks, strip lights on 12 V.
5. **Connect the amp** and test on battery and mains. Plug and unplug while music plays: there should be no dropout.
6. **AirTag adapter** (bench first, without the AirTag):
   - Cell only, no 5 V: J2 reads 3.3 V (or the cell voltage once it's below ~3.4 V).
   - Add 5 V: the module's charge LED lights and the 5 V supply current is ~0.36 A with a part-charged cell (much less when it's nearly full).
   - Then connect the AirTag. It plays its start-up sound once and should never chirp again when the boombox is switched on or off.

---

## 10. Still to check

- **IEC inlet fuse:** currently **F10AL250** (fast, 10 A, glass), which is far too large and the wrong type. Replace it with a **T3.15A H 250V** (time-lag, ceramic/high breaking capacity, almost certainly 5×20 mm, check the old one). The whole 230 V side draws ~1.3 A. A 10 A fuse would let a fault cook the 230V board's 2 mm tracks and the inlet wiring before blowing, and a time-lag type is needed for the PSU's switch-on inrush.
- **PSU voltage:** leave the LRS-100-24 at **24.0 V**. The amp's maximum is 26 V, and the LED board relay pulls in from ~22.3 V with the 12 V Zener (~23.4 V calculated with the 13 V 1N4743A; measured 22.2 V on the built board), so don't trim the PSU below 24 V.
- **Charger LED board:**
  - If the external charge LED is dim or dark, the charger's LED is probably wired common-anode, or you're tapping its anode. Try the bypass jumpers.
  - It only lights on mains, since the charger only runs then.
- **Arylic ring switch:** its LED must be rated for 3.3 V. Ones with built-in 12 V resistors won't light.
- **Parts from marketplaces:** test the LM74700 setup on the bench (step 2) before building it into the box.
- **Courtyard warnings:** KiCad reports a few overlapping part outlines (KiCad's generic 5.7 mm terminal outline vs. the real 4.1 mm KF127, the relay next to TB8). All were checked against the real part sizes and fit. These are the same spacings as the old boards.

---

## Sources
- Arylic Up2Stream Amp v3: 12–26 V input, 2×30 W @ 24 V — [Arylic comparison](https://www.arylic.com/pages/benchmark-1), [datasheet](https://www.boomaudio.de/media/pdf/10/c4/f1/Up2Stream_Amp2-0_v3_de.pdf)
- Mean Well LRS-100-24: 24 V 4.5 A, ±10 % adjust, hiccup OCP — [datasheet](https://www.meanwellaustralia.com.au/sites/default/files/2025-05/MEAN%20WELL%20LRS-100%20DATA%20SHEET.pdf)
- TI LM74700-Q1: 20 mV regulation, 80 µA IQ, 1 µA shutdown, VCAP ≥ 0.1 µF — [datasheet](https://www.ti.com/lit/ds/symlink/lm74700-q1.pdf)
- Omron G5V-2: DC24 1152 Ω / DC12 288 Ω, 75 % must-operate, 2 A contacts — [datasheet](https://omronfs.omron.com/en_US/ecb/products/pdf/en-g5v_2.pdf)
- IRLB8721 (Infineon/IR): 30 V, 8.7 mΩ @ 10 V, TO-220, G-D-S pinout. Any TO-220 N-MOSFET with ≥30 V and ≤15 mΩ in the same pinout is a drop-in alternative.
- G2RL-1-E pinout verified against KiCad's Omron footprint (coil, NC +15 mm, COM +20 mm, NO +25 mm)
