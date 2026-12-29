# Boominator — Soldering checklist (2026 rebuild)

From the five KiCad schematics. Reference designators match the silkscreen.
Part 1 is everything to collect before you start. Part 2 is what to take out for each board.

---

## 1. Collect everything

### Boards
- [ ] 5 PCBs: Power V1, 230V Distribution V3, LED Switch V4 (replaces the built V3), Fuse V4, AirTag V2

### ICs, regulators, transistors
- [ ] 1× LM74700QDBVRQ1 (SOT-23-6, tiny SMD) — Power
- [ ] 1× MBR2045CT (TO-220) — Power
- [ ] 1× IRLB8721 (TO-220) — Power
- [ ] 1× K7805M-1000 (3-pin SIP) — Power
- [ ] 1× R-78E12-0.5 (3-pin SIP) — LED
- [ ] 1× MCP1700-3302E/TO (TO-92) — AirTag
- [ ] 1× IRLZ44N (TO-220) — LED
- [ ] 1× 2N3904 (TO-92) — LED

### Diodes and LED
- [ ] 1× 1N4007 (or 1N5819 / any 1N400x) — Power
- [ ] 1× 1N4002 — AirTag
- [ ] 2× 1N4148 — LED
- [ ] 2× 1N4743A 13 V Zener — LED
- [ ] 1× red LED, 3 mm — LED

### Relays
- [ ] 1× Omron G2RL-1-E DC24 — Power
- [ ] 1× Omron G5V-2 DC12 — LED

### Capacitors and resistors
- [ ] 7× 10 µF 50 V ceramic, 5 mm pitch — Power 2, LED 3, AirTag 2
- [ ] 1× 470 µF 35 V electrolytic, 8 mm — Power
- [ ] 1× 100 nF ceramic, 5 mm pitch — Power
- [ ] 1× 47 kΩ (LED1 brightness) — LED
- [ ] 3× 10 kΩ — LED
- [ ] 1× 7.5 kΩ — LED
- [ ] 1× 2 kΩ — LED
- [ ] 1× 3.3 kΩ (PROG resistor on the TP4056 module) — AirTag

### Terminals and connectors
- [ ] 8× KF127 screw terminal, 2-pin, 5.0 mm — Power 5, 230V 1, LED 2
- [ ] 2× KF127 screw terminal, 3-pin, 5.0 mm — 230V 1, LED 1
- [ ] 1× 5.08 mm pluggable, 3-pin, horizontal (header + plug) — 230V
- [ ] 1× 5.08 mm pluggable, 4-pin, horizontal (header + plug) — Power
- [ ] 2× 3.5 mm pluggable, 2-pin, horizontal (header + plug) — Power
- [ ] 1× 3.5 mm pluggable, 2-pin, vertical (header + plug) — AirTag
- [ ] 1× KF350 screw terminal, 2-pin, 3.5 mm — AirTag
- [ ] 2× TM44007 4-pin connector — Fuse
- [ ] 1× Keystone 3557-10 blade-fuse holder — Fuse
- [ ] 1× 2.54 mm female header 1×4 + 1× 1×2 — AirTag

### Modules, fuses, hardware
- [ ] 1× TP4056 charger V2 module — AirTag
- [ ] 1× 16340 holder + cell — AirTag
- [ ] 1× 10 A ATO blade fuse (+ spares) — Fuse
- [ ] 1× T3.15A 5×20 ceramic fuse (+ spare) — IEC inlet, not a PCB
- [ ] M3 screw + nut + thermal paste — Power D1

---

## 2. Per board

### Power Board V1
Solder the SMD part first, then low to tall.
- [ ] U2 — LM74700QDBVRQ1 (SMD, check pin 1)
- [ ] D2 — 1N4007 (stripe to the silkscreen band)
- [ ] C1, C2 — 10 µF 50 V
- [ ] C4 — 100 nF
- [ ] U1 — K7805M-1000
- [ ] K1 — G2RL-1-E DC24
- [ ] C3 — 470 µF 35 V (mind the polarity)
- [ ] D1 — MBR2045CT, lying flat with an M3 screw + thermal paste
- [ ] Q1 — IRLB8721, upright
- [ ] TB1 PSU IN, TB2 BATTERY IN, TB4 VCC OUT, TB5 AUX GND, TB8 CHARGER — 5× KF127 2-pin
- [ ] TB3 5V OUT, TB7 LED STRIP — 2× 3.5 mm pluggable 2-pin
- [ ] TB6 ON/OFF SWITCH — 5.08 mm pluggable 4-pin

### 230V Distribution V3
- [ ] TB1 MAINS IN — 5.08 mm pluggable 3-pin
- [ ] TB2 CHARGER — KF127 2-pin
- [ ] TB3 PSU — KF127 3-pin

### LED Switch Board V4
- [ ] D1 — 1N4148, lying flat
- [ ] D3 — 1N4148, upright
- [ ] DZ1 — 1N4743A, upright (stripe to the silkscreen band)
- [ ] R1 — 47 kΩ (LED brightness)
- [ ] C1 — 10 µF 50 V
- [ ] C2 — 10 µF (25 V or 50 V)
- [ ] LED1 — red 3 mm (long leg = +)
- [ ] U1 — R-78E12-0.5
- [ ] K1 — G5V-2 DC12
- [ ] TB1 SWITCH — KF127 3-pin
- [ ] TB2 LED STRIP, TB3 POWER IN — 2× KF127 2-pin
- [ ] Q1 — IRLZ44N (TO-220, upright; metal tab faces the board's top edge as on the silkscreen)
- [ ] Q2 — 2N3904 (flat side as on the silkscreen)
- [ ] DZ2 — 1N4743A, upright (band to the square pad)
- [ ] R2, R3, R6 — 10 kΩ
- [ ] R4 — 2 kΩ
- [ ] R5 — 7.5 kΩ
- [ ] C3 — 10 µF 50 V

### Fuse Board V4
- [ ] CN1, CN2 — 2× TM44007
- [ ] F1 — Keystone 3557-10 holder
- [ ] 10 A ATO fuse, fitted after soldering

### AirTag Battery Adapter V2
- [ ] D1 — 1N4002
- [ ] C1, C2 — 2× 10 µF 50 V
- [ ] U1 — MCP1700-3302E/TO (flat side to the silkscreen)
- [ ] M1 — 1×4 + 1×2 female headers (solder them with the module plugged in so they line up)
- [ ] TP4056 module with its PROG resistor swapped to 3.3 kΩ
- [ ] J1 5V IN — 3.5 mm pluggable 2-pin vertical
- [ ] J2 AIRTAG — KF350 2-pin
- [ ] BAT1 — 16340 holder; insert the cell last, + to +
