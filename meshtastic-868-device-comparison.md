# Meshtastic 868 MHz Device Comparison

> **Scope:** this compares **standalone Meshtastic devices** for **security-force, tactical-team, and field-operations use** on **868 MHz / EU868**. The evaluation lens is deployment fitness for small-unit operations: enclosure durability, battery discipline, BLE stability for ATAK/iTAK integration, onboard GPS for position reporting, and antenna upgrade potential. Devices are drawn from official vendor product pages that clearly show Meshtastic support and EU868 availability.>
> **Method:** each device was checked for 868-support evidence, enclosure and power-path reality, and normalized into a single matrix.

## Notes and caveats

- **Max TX** is normalized as a **board/radio class estimate** when the Meshtastic page did not give a hard product number. For most `SX1262`, `LR1110`, and `LR1121` devices that means **22 dBm-class**; for `SX127x` boards it means **20 dBm-class**;
- **RX sensor** was interpreted as **receiver / LoRa radio path**, because that is the most comparable field exposed on the linked hardware pages.
- **Unknown / n/s** means the field was **not clearly stated** on the Meshtastic page **or on the official vendor docs/product pages checked in this revision**. The matrix stays conservative rather than guessing.
- **Official-source refresh:** this revision backfills fields from vendor pages/docs where available.
- **Price** is a **broad street-price ballpark** for a typical single-device purchase and varies by bundle, region, tax, and storefront.
- **No device in this matrix is MIL-SPEC.** The best-rated enclosures reach IP66–IP67 (consumer/industrial waterproofing). None are rated for blast, crush, NBC decontamination, or military drop standards. Field hardening (pouches, dry bags, strain relief) is the operator's responsibility.

## Use cases

**Deployment profile:** ~15 devices across 3–5 teams, EU868, Baltic states, mixed open terrain / forest / urban. Typical mission window 6–48 hours with no reliable resupply.

### Operational roles and node mix

| Role | Node type | Primary requirements |
|---|---|---|
| **Operator handheld** | Carried by each team member connected to ATAK/iTAK | GPS, stable BLE, sealed enclosure, ≥6 h battery |
| **Team leader / CP handheld** | Same as above, sometimes used standalone without phone | GPS, BLE, longer battery, rugged enclosure |
| **Vehicle node** | Mounted in vehicle, powers from vehicle 12 V or USB | Relay capability (ROUTER_CLIENT), SMA antenna for external mount, GPS |
| **Portable relay / OP node** | Placed at elevated terrain feature, forest edge, or rooftop for the duration of the operation | Low power draw, ROUTER role, external antenna, weatherproof |
| **TOC / base node** | Fixed, mains or generator power, serves as mesh anchor and ATAK server relay | External antenna, backhaul (Ethernet/Wi-Fi MQTT), high TX, stable uptime |

### Terrain and propagation context

| Terrain type | Realistic 868 MHz range (handheld to handheld) | Planning implication |
|---|---|---|
| Open field / flat farmland | 3–8 km | Terrain relief (ridges, drainage ditches) can gate range significantly; relay on high ground |
| Forest / wooded | 0.5–2 km | Tree canopy absorbs 868 MHz strongly; a relay 10 m above canopy level is more valuable than doubling TX power |
| Urban / built-up | 0.2–1 km | Multipath and building attenuation dominate; range is per-block and highly variable; plan one relay per 400–600 m |
| Forest edge / open-to-wooded | 1.5–4 km | Best relay siting: a node at the woodland boundary serves both regimes |

> These are **planning estimates**, not guarantees. Actual range depends on antenna height, vegetation density, building mass, local noise floor, and the modem preset in use.

### ATAK / iTAK integration

Each Meshtastic device pairs to a phone or tablet running **ATAK** (Android) or **iTAK** (iOS) via Bluetooth. The mesh acts as a radio backhaul, extending ATAK reach into areas without cellular or Wi-Fi coverage.

| ATAK/iTAK function | What travels over the mesh | Device implications |
|---|---|---|
| **Chat** | Meshtastic text messages surfaced inside ATAK via the Meshtastic plugin | Reliable BLE pairing is non-negotiable; devices with known BLE reconnect issues are unsuitable |
| **Location sharing (PLI)** | Each node's GPS position broadcast as a Meshtastic position packet; ATAK displays it as a moving map overlay | **Onboard GPS is a first-class requirement** — phone GPS over BLE adds a dependency in the location path and drains the phone battery |
| **Reports / forms** | Structured messages (SALUTE, MEDEVAC, SPOTREP) sent as Meshtastic channel messages | No special hardware requirement beyond stable connectivity and adequate payload size |

**Practical consequences for device selection:**

- **BLE stability over raw TX power.** A device that drops BLE kills the ATAK feed even if RF range is fine.
- **Onboard GPS is non-negotiable for PLI.** Devices without GPS are unsuitable for operator handheld roles.
- **Screen and standalone UI are secondary.** ATAK on the phone is the primary UI; an onboard screen is useful for field diagnostics, not primary operation.
- **Battery duration must cover the operator's shift without competing with the phone.** Both device and phone draw from the same power bank pool in the field.
- **Position broadcast interval:** 30–60 s with smart position enabled is the recommended baseline. Reduce interval in high RF-exposure environments; disable position broadcast entirely if OPSEC requires silence on that channel.

## Why nRF52840 is the better fit here

- **Longer battery life:** for 6-48 hour portable use, nRF52840 is materially easier to live with than ESP32 because it wastes less power at idle and in normal handheld duty.
- **Better handheld bias:** most nRF52840 Meshtastic devices are built around tracker, pocket, and handset roles rather than display-heavy or desk-powered use.
- **Cleaner reliability story:** no Wi-Fi radio means less power overhead, less heat, and fewer reasons to choose a bigger battery just to get through a mission-length day.
- **Better match for your shortlist:** for EU868 mixed forest/city/open-terrain use, the main gains come from battery discipline, antenna quality, enclosure quality, and role-correct packaging, which lines up better with the stronger nRF52840 devices in this comparison.

## Specification matrix

The matrix covers all **packaged, issuable Meshtastic devices** with confirmed EU868 support. Columns are ordered by tactical relevance: enclosure protection and operating temperature matter more than headline TX power for field deployment.

**Column guide — what matters for tactical selection:**

| Column | What to look for | Red flag |
|---|---|---|
| **IP rating** | IP65 minimum for field carry; IP66+ preferred | `n/s` = no claim = assume no protection |
| **Op temp** | Must cover Baltic conditions (−10 °C and below in winter) | `n/s` = untested/undisclosed |
| **GPS unit** | Named GNSS module = confirmed onboard GPS | `n/s` = no GPS, unsuitable for PLI |
| **Battery / replaceability** | Larger capacity + Med/Easy replaceability = longer field life | Hard + small = single-use per shift |
| **Antenna conn** | SMA / RP-SMA = field-swappable antenna | Fixed internal = no upgrade path |
| **Ant upgrade** | Easy = standard adapters work | Hard / None = locked to stock antenna |
| **Bluetooth** | BLE 5.0+ preferred for ATAK stability | Older BLE or unstable stack = ATAK feed risk |
| **RTC** | Useful for timestamped logs when GPS fix is lost | `n/s` = clock resets on power cycle |

| # | Device | Max TX | RX / radio | GPS unit | Display | IP rating | Op temp | Battery type | Battery connection | Replaceability | Antenna | Antenna conn | Ant upgrade | Ant docs | Ant buy | UI | Bluetooth | RTC | Docs | Buy | Approx price |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | WisMesh Pocket V2 | 22 dBm-class | RAK4631 (nRF52840 + SX1262) | built-in GNSS | 1.3" OLED | IP66 | n/s | built-in Li-ion, 3200 mAh | USB-C charging | Hard | external antenna included | SMA | Easy | [docs](https://store.rakwireless.com/products/blade-antenna) | [buy](https://store.rakwireless.com/products/blade-antenna) | minimal | LoRa + BLE | n/s | [docs](https://docs.rakwireless.com/product-categories/meshtastic/wismesh-pocket-v2/overview/) | [buy](https://hexaspot.com/collections/wisblock-kits/products/wismesh-pocket-v2-ready-to-use-meshtastic-device) | EUR99 + shipping |
| 2 | WisMesh Pocket Mini | 22 dBm-class | SX1262 | n/s | n/s | n/s | n/s | built-in Li-ion, 1000 mAh | USB-C charging | Hard | internal antenna | fixed internal | Hard | n/s | n/s | minimal | BLE 5.0 | n/s | [docs](https://docs.rakwireless.com/product-categories/meshtastic/wismesh-pocket-mini/overview/) | [buy](https://store.rakwireless.com/products/wismesh-pocket-mini?variant=44253549461702&utm_source=docs_center&utm_medium=cta&utm_campaign=crossdomain&utm_content=meshtastic_wismesh_pocket_mini&utm_term=buy_from_store) | $35-$60 |
| 3 | WisMesh Tag | 22 dBm-class | SX1262 | AT6558R | none | IP66 | -20 to +60 C | built-in Li battery, 1000 mAh | magnetic charge | Hard | internal GNSS/LoRa/BLE antennas | fixed internal | Hard | n/s | n/s | reset/boot + user btn | BLE 5.0 | n/s | [docs](https://docs.rakwireless.com/product-categories/meshtastic/wismesh-tag/overview/) | [buy](https://store.rakwireless.com/products/wismesh-tag-meshtastic-gps-lora-tracker-ip66?utm_source=docs_center&utm_medium=cta&utm_campaign=crossdomain&utm_content=meshtastic_wismesh_tag&utm_term=buy_from_store) | ~$39-$50 |
| 4 | WisMesh TAP | 22 dBm-class | SX1262 | n/s | large TFT touch + on-screen keyboard | IP65 | n/s | built-in Li-ion, 3600 mAh | USB-C charging | Hard | 2 dBi rubber antenna | n/s | Easy | [docs](https://store.rakwireless.com/products/blade-antenna) | [buy](https://store.rakwireless.com/products/blade-antenna) | touch + on-screen keyboard | BLE 5.0 | n/s | [docs](https://docs.rakwireless.com/product-categories/meshtastic/wismesh-tap/overview/) | [buy](https://store.rakwireless.com/products/wismesh-tap?utm_source=docs_center&utm_medium=cta&utm_campaign=crossdomain&utm_content=meshtastic_wismesh_tap&utm_term=buy_from_store) | $85-$130 |
| 5 | T-Echo | 22 dBm-class | SX1262 | L76K multi-system GNSS (GPS/GLONASS/BeiDou/QZSS) | 1.54" E-ink, 200x200 | n/s | n/s | built-in Li battery, 850 mAh | n/s | Hard | external rubber duck antenna included | SMA (case-mounted, externally accessible) | Easy | n/s | [buy](https://hexaspot.com/products/flexible-lora-antenna-868mhz) | buttons | BT 5.0 | n/s | [docs](https://meshtastic.org/docs/hardware/devices/lilygo/techo/) | [buy](https://lilygo.cc/products/t-echo-meshtastic?variant=45315790405813) | $48.49 |
| 6 | T-Echo Plus | 22 dBm-class | SX1262 | L76K multi-system GNSS (GPS/GLONASS/BeiDou/QZSS) | 1.54" E-ink, 200x200 | n/s | n/s | built-in Li battery, 2400 mAh | MX 1.25mm battery connector + USB-C charging | Med | external whip antenna included | SMA (case-mounted, externally accessible) | Easy | n/s | [buy](https://hexaspot.com/products/flexible-lora-antenna-868mhz) | buttons + buzzer + haptic | BT 5.0 | PCF8563 | [docs](https://github.com/Xinyuan-LilyGO/T-Echo) | [buy](https://lilygo.cc/products/t-echo-plus) | $64.22 |
| 7 | Mesh Node T114 | 21 dBm | SX1262 (-135 dBm) | optional L76K | optional 1.14" TFT | n/s | -20 to 70 C | 3-4.2V battery | SH1.25-2 battery + SH1.25-2 solar + 1.25x8 GPS + USB-C | Easy | external | IPEX1.0 | Easy | n/s | n/s | buttons | BT 5.0 | n/s | [docs](https://heltec.org/project/mesh-node-t114/) | [buy](https://heltec.org/project/mesh-node-t114/) | $35-$70 |
| 8 | Seeed Card Tracker T1000-E | 22 dBm-class | LR1110 | AG3335 GPS | none | IP65 | -20 to 60 C | rechargeable Li battery, 700 mAh | magnetic charging cable | Hard | internal GNSS/LoRa/BLE | fixed internal | None | n/s | n/s | 1 button + LED + buzzer | BT 5.1 | n/s | [docs](https://wiki.seeedstudio.com/t1000_e_intro/) | [buy](https://msh.to/tracker-t1000-e/) | $50-$90 |
| 9 | Wio Tracker L1 Pro | 22 dBm-class | SX1262 | L76K (GPS/BeiDou/GLONASS/QZSS) | 1.3" OLED | n/s | n/s | built-in Li-ion, 2000 mAh | USB-C + solar 2.0mm 2p + built-in battery | Hard | 3 dBi LoRa antenna | n/s | Med/unk | n/s | n/s | n/s | BT 5.0 | n/s | [docs](https://wiki.seeedstudio.com/wio_tracker_l1_node/) | [buy](https://www.seeedstudio.com/Wio-Tracker-L1-Pro-p-6454.html) | $42.90 |
| 10 | Nano G2 Ultra | 22 dBm-class | SX1262 | ATGM336H-5N | 1.3" OLED | n/s | n/s | optional 3.7V 603450 Li-poly | JST 1.25mm + USB-C | Med | internal wideband PCB antenna | fixed internal | Hard | n/s | n/s | 2 buttons + 3 switches | BT 5.4 | NXP PCF8563 | [docs](https://wiki.uniteng.com/en/meshtastic/nano-g2-ultra) | [buy](https://shop.uniteng.com/product/meshtastic-mesh-device-nano-g2-ultra/) | $60-$100 |
| 11 | ThinkNode M1 | 22 dBm-class | SX1262 | GPS (GPS/GLONASS/BeiDou/QZSS) | 1.54" EPD | IP66 | -10 to 50 C | built-in Li battery, 1200 mAh | USB-C charging | Hard | external | RP-SMA | Easy | n/s | n/s | buttons + switches | BT 5.0 | RTC | [docs](https://www.elecrow.com/wiki/ThinkNode-M1_Transceiver_Device%28Meshtastic%29_Power_By_nRF52840.html) | [buy](https://www.elecrow.com/thinknode-m1-meshtastic-lora-signal-transceiver-powered-by-nrf52840-with-154-screen-support-gps.html) | ~ EUR50 + delivery |
| 12 | R1 Neo | 22 dBm-class | SX1262 | dual GNSS (GPS/BDS) | none | water resistant (no IP stated) | n/s | protected Li-ion polymer, 1500 mAh | USB-C data + power, 2h fast charge | Hard | flexible whip antenna | SMA | Easy | [docs](https://muzi.works/products/whip-antenna-17cm) | [buy](https://hexaspot.com/products/flexible-lora-antenna-868mhz) | 1 button + LED + buzzer | BT 5 LE | onboard RTC | [docs](https://meshtastic.org/docs/hardware/devices/muziworks/r1-neo/) | [buy](https://muzi.works/products/r1-neo-complete-meshtastic-device) | $89 |
| 13 | CanaryOne | 22 dBm-class | SX1262 | ATGM336H-5N-71 | none | n/s | n/s | Li-ion, 1200 mAh3.7v 1,200 mAh | USB-C charging | Med/unk | external Kyocera 9000046-XLPDNB | SMA | Easy | [docs](https://www.kyocera-avx.com/products/antennas/ism/) | [buy](https://eu.mouser.com/ProductDetail/Kyocera-AVX/9000046-XLPDNB) | 2 buttons | BT 5.0 | n/s | [docs](https://meshtastic.org/docs/hardware/devices/community-supported/canary/) | [buy](https://canaryradio.io/products/canaryone) | EUR140 |
| 14 | Node MKI | 21 dBm-class | SX1262 | L76K GNSS | 1.14-inch TFT | n/s | -20 - +60 | Li-ion, 4000 mAh | USB-C charging | Med | external Taoglas 868 whip | SMA(M) | Med/unk | n/s | [buy](https://eu.mouser.com/ProductDetail/Taoglas/FP.868.07.0100A) | 2 buttons | BT 5.0 | n/s | [docs](https://mesh2go.com/products/node-mki) | [buy](https://mesh2go.com/products/node-mki?variant=56854797680905) | EUR139 |
| 15 | GAT562 Mesh Tracker | 22 dBm-class | SX1262 | built-in GNSS | 1.3" TFT | n/s | n/s | built-in Li-ion, 2500 mAh | USB charging | Hard | n/s | n/s | n/s | n/s | n/s | n/s | BT 5.0 | n/s | [docs](https://shop.mtoolstec.com/product/gat562-mesh-tracker) | [buy](https://shop.mtoolstec.com/product/gat562-mesh-tracker) | $70-$100 |
| 16 | GAT562 30s Kit | 30 dBm-class | SX1262 | n/s | 1.3" TFT | n/s | n/s | 2x18650 shell / 2500 mAh listed | battery shell + USB power | Easy | n/s | n/s | n/s | n/s | n/s | TFT + joystick + buzzer/LED | BT 5.0 | n/s | [docs](https://shop.mtoolstec.com/product/gat562-30s-kit-30dbm-mesh-device?srsltid=AfmBOopPaGpbx7a6dZ60JnMgsGJ7bnfmzkLv_vYF4ZGO2O411q78a6OH) | [buy](https://shop.mtoolstec.com/product/gat562-30s-kit-30dbm-mesh-device?srsltid=AfmBOopPaGpbx7a6dZ60JnMgsGJ7bnfmzkLv_vYF4ZGO2O411q78a6OH) | n/s |

## Device-by-device notes

### WisMesh Pocket V2

**Pros:** the Hexaspot listing makes this a much clearer all-in-one handheld: 1.3-inch OLED, built-in GNSS, 3200 mAh battery, IP66 enclosure, external SMA antenna, internal BLE antenna, and expansion space for WisBlock sensors under the hood.
**Cons:** the product is explicitly framed as phone-paired for messaging rather than a standalone communicator, and the packaged handheld design is still less user-serviceable than buying the base modules yourself.
**Best fit:** ready-to-use EU868 field or daily-carry node for users who want a more capable handheld than tracker-style tags without assembling a WisBlock build.

### WisMesh Pocket Mini

**Pros:** same low-friction RAK approach in a smaller package.
**Cons:** even less room for user service and expansion than Pocket V2, and public hardware details are sparse.
**Best fit:** smallest RAK-ready handheld/pocket node if compactness matters more than extensibility.

### WisMesh Tag

**Pros:** IP66, GPS, and a compact rugged tracker shape make it one of the cleaner tracker-oriented RAK products.
**Cons:** integrated antenna and magnetic charging point to sealed-product tradeoffs; battery replacement is not a field-friendly story.
**Best fit:** asset or personal tracking where ruggedness matters more than screen/UI.

### WisMesh TAP

**Pros:** touch UI without needing a phone, IP65 enclosure, and RAK power discipline.
**Cons:** touch-first handhelds are usually less battery-efficient and more compromise-prone than simpler nodes, and RF details are less transparent than the repeater line.
**Best fit:** messaging-focused handheld when phone-free operation matters.

### T-Echo

**Pros:** compact handheld with nRF52840, SX1262, 1.54-inch e-paper, L76K multi-system GNSS, ABS enclosure, RTC, FCC/CE certified, and a **case-mounted external SMA connector** with rubber duck antenna included — antenna swaps require no case-opening. Optional BME280 variant available.
**Cons:** LilyGO does not publish an IP rating or operating-temperature spec; the 850 mAh battery is modest for shifts beyond ~6 h.
**Best fit:** compact, affordable text-first Meshtastic handheld with GNSS and real antenna upgrade headroom.

### T-Echo Plus

**Pros:** the Plus keeps the same low-power nRF52840, SX1262 radio, e-paper display, and GNSS package as the base T-Echo but materially improves field usability with a 2400 mAh battery, BHI260AP IMU, buzzer, haptic motor, 1/4-inch mount, and finger loop. Unlike the base T-Echo's internal U.FL-only connector, the Plus has a **case-mounted external SMA connector** with a whip antenna included — meaning antenna upgrades work without opening the case.
**Cons:** LilyGO does not publish an IP rating or operating-temperature spec; the Plus remains a sealed handheld (battery not field-replaceable).
**Best fit:** users who want e-paper, GNSS, SMA antenna flexibility, and a long-runtime handheld in a compact carabiner-friendly package.

### Mesh Node T114

**Pros:** nRF52 base, external LoRa connector, and cleaner role fit than many generic ESP boards.
**Cons:** still lacks the packaging confidence of the best dedicated outdoor hardware.
**Best fit:** solid portable or light fixed node when you want Heltec but not a big screen.

### Seeed Card Tracker T1000-E

**Pros:** strong tracker form factor, IP65, integrated GPS, and genuinely portable packaging.
**Cons:** the Meshtastic page explicitly notes LR1110 receive caveats with older SX127x traffic, and the sealed magnetic-charge design is not user-service-friendly.
**Best fit:** modern tracker node where interoperability caveats are acceptable.

### Wio Tracker L1 Pro

**Pros:** the cheapest packaged Meshtastic device in the matrix with onboard GNSS, 2000 mAh battery, solar trickle input, and BLE 5.0 — all at $42.90.
**Cons:** the product page describes a **3D-printed enclosure**, not an injection-molded one; FDM-printed shells have layer-line gaps and provide no waterproofing, and Seeed publishes no IP rating or operating-temperature spec; the OLED display washes out in direct sunlight.
**Best fit:** indoor nodes, sheltered installs, or operators who plan to fit an aftermarket case; **not suitable for outdoor field issue without enclosure modification**.

### Nano G2 Ultra

**Pros:** multi-region support, integrated GPS, and BT 5.4 make it one of the more modern compact options.
**Cons:** the internal wideband antenna is convenient but less upgrade-friendly than a clean external connector.
**Best fit:** premium compact personal node or discreet vehicle node.

### ThinkNode M1

**Pros:** IP66, multi-GNSS, 1.54" EPD, RTC, USB-C charging, and RP-SMA make it a more complete rugged handheld/tracker than the old row suggested.
**Cons:** sealed battery servicing is still not easy, and the ABS enclosure plus -10 to 50 C operating range are less confidence-inspiring than heavier-duty outdoor hardware.
**Best fit:** rugged personal/mobile tracker node with an onboard status display.

### R1 Neo

**Pros:** the official Muzi page confirms a triple-gasket sealing design — O-ring on the custom SMA connector, IP68-rated USB-C port, and a compression gasket on the enclosure base — paired with built-in GPS/BDS, onboard RTC, 1500 mAh battery with fast charge, and an SMA-connected flexible whip antenna.
**Cons:** Muzi does not publish an overall IP rating for the complete device (only the USB-C port is individually IP68 rated); there is no screen; one-button UI; stock has historically been limited.
**Best fit:** compact ready-to-use field or tracker-style node for users who want a well-sealed Meshtastic device with GPS and SMA antenna flexibility rather than a DIY board build. The triple gasket design provides meaningful weather resistance even without a published overall IP rating.

### CanaryOne

**Pros:** purpose-built rugged Meshtastic handheld with nRF52840, SX1262, onboard GNSS, SMA antenna flexibility, and an official Meshtastic community-supported page.
**Cons:** expensive, niche, and more supply-limited than the mainstream LilyGO / RAK / Seeed ecosystem.
**Best fit:** buyers who want a tougher off-list handheld and accept the smaller ecosystem.

### Node MKI

**Pros:** ready-to-deploy EU product built around the Heltec Mesh Node T114 Rev. 2.0, paired with a tuned 868 MHz whip and a large 4000 mAh battery, so it makes sense for users who want a packaged field node instead of a board project.
**Cons:** pricing is far above buying the underlying board yourself, and the value is in packaging and support rather than a fundamentally better radio platform.
**Best fit:** EU users who want a turnkey field / preparedness node with minimal DIY work.

### GAT562 Mesh Tracker

**Pros:** the fetched MTools listing gives it a stronger packaged-node story than a generic dev board: nRF52840, SX1262, built-in GNSS, 1.3-inch TFT, 2500 mAh battery, and a molded housing in a ready-to-use Meshtastic device.
**Cons:** the public detail is still thin where serious recommendations are won or lost; antenna path, connector type, IP/weather claims, battery serviceability, and broader ecosystem maturity are not clearly documented, and the Alibaba listing adds very little technical confidence.
**Best fit:** all-in-one personal tracker or light handheld for users who want a bigger-battery ready-made node and accept limited RF and mechanical transparency.

### GAT562 30s Kit

**Pros:** this variant is more interesting than the base GAT562 from a deployment perspective because the listing explicitly frames it as a higher-power filtered device, adds a replaceable `2x18650` battery shell, and exposes multiple firmware paths including UF2, OTA DFU, and a browser flasher.
**Cons:** it still has the same thin public RF transparency on antenna system and connector details, and the vendor FAQ directly admits unstable behavior from weak USB power when pushing `1 W` output, which makes the power-path story less polished than the headline `30 dBm` claim suggests; the housing story also reads more like a kit/platform than a finished field appliance.
**Best fit:** portable high-power node, vehicle install, or temporary fixed relay for users who want a more experimental off-list platform and accept meaningful power and packaging caveats.

## Cheapest tactical handhelds (EU868 / ATAK use)

> **Scope:** two cheapest handheld devices from the matrix above that satisfy the tactical / ATAK-connected use case defined in this document: **onboard GPS** (non-negotiable for PLI), **stable BLE 5.x**, **868 MHz**, and enough battery for a full operator shift. Ranked cheapest-first by street price.

### Tactical handheld requirements recap

| Requirement | Why it matters |
|---|---|
| Onboard GPS | ATAK PLI without depending on the phone's GPS; keeps the BLE failure domain separate from the location path |
| Stable BLE | ATAK feed dies if the device drops pairing repeatedly |
| 868 MHz / EU868 | Baltic states / EU legal operation |
| Battery ≥ 6 h under field load | Covers a typical operator shift without swapping power banks |
| Packaged / sealed device | Team issue without board-level DIY per unit |

### Shortlist

| Rank | Device | Approx price | MCU | GPS | Display | Battery | IP | Antenna | Key tactical trade-offs |
|---|---|---|---|---|---|---|---|---|---|
| 1 | **ThinkNode M1** | **~EUR50** | nRF52840 | GPS/GLONASS/BeiDou/QZSS | 1.54" EPD (sunlight readable) | 1200 mAh | **IP66** | **RP-SMA (external)** | Only device with a published IP rating and an external antenna connector; best field durability at this price tier; 1200 mAh is the shortest runtime — pair with a USB-C power bank for shifts beyond ~8 h |
| 2 | **T-Echo Plus** | **$64.22** | nRF52840 | L76K multi-system | 1.54" e-ink (sunlight readable) | **2400 mAh** | not stated | **SMA (external)** | Best standalone runtime (2400 mAh covers a full shift); MX 1.25mm connector enables cell replacement; finger loop + 1/4" mount + haptic + RTC; **external SMA** allows antenna swaps; no IP rating |

### Device notes

#### T-Echo Plus — most compact and sunlight-readable ($64.22)

nRF52840 platform with e-ink display (readable in direct sunlight, unlike OLED), multi-system GNSS, BLE 5.0, and a 2400 mAh battery that actually covers a full operator shift. The MX 1.25mm battery connector makes cell replacement achievable — unlike the other two. Finger loop and 1/4-inch mount add practical carry options. Has a **case-mounted external SMA connector** — antenna upgrade is straightforward. **Weakness:** no published IP rating. Best choice when weight, display readability, battery replaceability, and antenna upgradability matter more than weather protection.

#### ThinkNode M1 — best field durability of the three (~EUR50)

The standout pick at this price tier for actual tactical field use: **IP66** enclosure is the only published weather protection in this shortlist, **RP-SMA** connector enables antenna upgrades (better whip, vehicle antenna, directional), nRF52840 for battery efficiency, EPD display, onboard GNSS, and RTC. **Weakness:** 1200 mAh battery sits between the other two; sealed battery limits field swap; ABS enclosure and -10 to 50 °C operating range are respectable but not mil-spec. For a Baltic states mixed-terrain deployment with 6–48 h shifts, this is the recommended buy among the three because the IP66 and external antenna flexibility close real operational gaps the other two cannot.

### Recommendation

> **Buy ThinkNode M1 as the primary issue device.** IP66 and RP-SMA close real operational gaps — weather protection and antenna upgradability — that neither alternative provides at this price. Pair each unit with a USB-C power bank for shifts beyond ~8 h.
>
> **T-Echo Plus** is the better choice when operators need the longest standalone battery life and display readability without a power bank tether. Keep it in a chest rig or dry bag; it has no IP rating.
>

## Routers / stations

This section covers the **TOC / base / fixed-router** role rather than team-carried handheld use. The priorities change accordingly:

- **Stable external power beats battery convenience.** A base node should run cleanly from vehicle, mains, solar, or other always-on power rather than depend on power banks.
- **External antenna flexibility is mandatory.** The best base nodes make mast, roof, or elevated antenna installation straightforward.
- **Backhaul only matters when it actually helps the TOC.** Ethernet and MQTT are useful for dashboards, bridging, and logging, but they do not replace a solid RF node.
- **Serviceability matters more than pocketability.** A fixed node should be easy to mount, inspect, and keep running over repeated deployments.

### Router / station specification matrix

| # | Device | Node class | Radio / platform | TX class | Backhaul | Power input | Battery / solar | Enclosure | Antenna connector | Mounting / install fit | Serviceability | Meshtastic support | Docs | Buy | Approx price |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Station G2 | high-power base station | ESP32-S3 + SX1262 + PA/LNA | 35 dBm PA-class | Wi-Fi / BLE | USB-C PD or 9-19V DC | none | rugged fixed-node body, no IP stated | SMA | strong fixed / rooftop / vehicle-base fit | Med | official | [docs](https://meshtastic.org/docs/hardware/devices/b-and-q-consulting/station-series/) | [buy](https://msh.to/station-g2/) | $150-$220 |
| 2 | WisMesh Repeater | outdoor repeater | RAK4630 (nRF52840 + SX1262) | 22 dBm-class | none | 5-16V DC | optional 5.2Ah battery + optional solar | IP67 | RP-SMA | strong pole / wall / outdoor relay fit | Med | official | [docs](https://meshtastic.org/docs/hardware/devices/rak-wireless/wismesh/repeater/) | [buy](https://msh.to/wismesh-repeater) | $140-$220 |
| 3 | WisMesh Repeater Mini | compact outdoor repeater | RAK4631 (nRF52840 + SX1262) | 22 dBm-class | none | USB-C + solar path | built-in 3200 mAh + integrated solar | IP67 | RP-SMA | compact wall / pole / discreet relay fit | Med | official | [docs](https://meshtastic.org/docs/hardware/devices/rak-wireless/wismesh/repeater/) | [buy](https://store.rakwireless.com/products/wismesh-repeater-mini) | $90-$140 |
| 4 | WisMesh Ethernet MQTT Gateway | wired gateway / bridge | RAK4631 (nRF52840 + SX1262) + Ethernet | 22 dBm-class | Ethernet / MQTT, optional PoE | external power or PoE | none | optional IP67 Unify enclosure | RP-SMA | indoor rack / cabinet / sheltered outdoor fit | Med | official | [docs](https://meshtastic.org/docs/hardware/devices/rak-wireless/wismesh/gateway/) | [buy](https://msh.to/wismesh-ethernet-gateway) | $110-$180 |
| 5 | WisMesh WiFi MQTT Gateway | Wi-Fi gateway / bridge | RAK11200 (ESP32) + SX1262 | 22 dBm-class | Wi-Fi / MQTT | 5V external power | none | optional IP67 Unify enclosure | RP-SMA | indoor or sheltered bridge-node fit | Med | official | [docs](https://meshtastic.org/docs/hardware/devices/rak-wireless/wismesh/gateway/) | [buy](https://store.rakwireless.com/products/wismesh-wifi-mqtt-gateway) | $90-$160 |
| 6 | SenseCAP Solar Node | solar relay node | XIAO nRF52840 Plus + Wio-SX1262 | 22 dBm-class | none | solar + USB-C | solar path, battery-backed | IPX5 | external antenna | strong off-grid relay fit | Med | official vendor Meshtastic support | [docs](https://wiki.seeedstudio.com/meshtastic_solar_node/) | [buy](https://www.seeedstudio.com/SenseCAP-Solar-Node-p-6421.html) | $60-$120 |
| 7 | Heltec Mesh Node T114 + solar kit | outdoor kit node | nRF52840 + SX1262 | 21 dBm | none | solar + USB-C | 1-4x18650 in enclosure kit | IP67 kit | IPEX to external antenna in kit | good outdoor DIY relay fit | Easy | official vendor Meshtastic-compatible platform | [docs](https://heltec.org/project/solar-kit-for-dev-board-waterproof-enclosure-for-outdoor-meshtastic-meshcore/) | [buy](https://heltec.org/project/solar-kit-for-dev-board-waterproof-enclosure-for-outdoor-meshtastic-meshcore/) | $80-$140 |
| 8 | T-Beam Supreme | board-class base / vehicle node | ESP32-S3 + SX1262 | 22 dBm-class | Wi-Fi / BLE | USB-C | removable 18650 | n/s | SMA | indoor / vehicle / temporary fixed fit | Easy | official vendor Meshtastic support | [docs](https://wiki.lilygo.cc/get_started/en/LoRa_GPS/T-Beam-SUPREME/T-Beam-SUPREME.html) | [buy](https://lilygo.cc/products/t-beam-supreme) | $45-$75 |
| 9 | T-Beam S3-Core | starter base / vehicle node | ESP32-S3 + SX1262 | 22 dBm-class | Wi-Fi / BLE | USB-C | removable 18650 | n/s | SMA | indoor / vehicle / temporary fixed fit | Easy | official vendor Meshtastic support | [docs](https://wiki.lilygo.cc/get_started/en/Meshtastic/Meshtastic_lilygo.html) | [buy](https://lilygo.cc/products/t-beam-s3-core) | $30-$60 |
| 10 | GAT562 30s Kit | high-power relay kit | SX1262 high-power filtered device | 30 dBm-class | n/s | USB power + battery shell | 2x18650 shell / 2500 mAh listed | n/s | n/s | temporary fixed / vehicle / experimental relay fit | Med | vendor Meshtastic support | [docs](https://shop.mtoolstec.com/product/gat562-30s-kit-30dbm-mesh-device?srsltid=AfmBOopPaGpbx7a6dZ60JnMgsGJ7bnfmzkLv_vYF4ZGO2O411q78a6OH) | [buy](https://shop.mtoolstec.com/product/gat562-30s-kit-30dbm-mesh-device?srsltid=AfmBOopPaGpbx7a6dZ60JnMgsGJ7bnfmzkLv_vYF4ZGO2O411q78a6OH) | n/s |

### Router / station notes

### Station G2

**Pros:** the strongest single-box RF base option in this document: explicit PA/LNA hardware, SMA antenna socket, and clean external-power options make it role-correct for a TOC or rooftop node.
**Cons:** higher power draw, higher cost, and ESP32-class overhead make it less attractive if you only need a simple low-power relay.
**Best fit:** main base station, rooftop router, or serious vehicle-mounted command-post node.

### WisMesh Repeater

**Pros:** one of the cleanest deployment-first Meshtastic products available for fixed use: IP67 enclosure, solar friendliness, low-power nRF52 core, and a role that matches the hardware.
**Cons:** less integration-focused than a gateway and not the cheapest path into fixed infrastructure.
**Best fit:** outdoor router or repeater when durability and low maintenance matter more than backhaul features.

### WisMesh Repeater Mini

**Pros:** keeps the same role-correct repeater logic in a smaller package with integrated solar behavior and easier discreet placement.
**Cons:** the smaller format gives you less installation flexibility and less room to treat it like a semi-permanent mast appliance.
**Best fit:** compact outdoor relay point where the full-size repeater is awkward.

### WisMesh Ethernet MQTT Gateway

**Pros:** the strongest ready-made bridge node here because Ethernet is a better uptime story than Wi-Fi when the TOC needs dashboards, logging, or MQTT integration.
**Cons:** it is more of a bridge and backhaul appliance than the most RF-focused standalone base station.
**Best fit:** command-post bridge node, wired base install, or sheltered infrastructure link.

### WisMesh WiFi MQTT Gateway

**Pros:** easier to place where Ethernet is inconvenient while still giving the mesh a straightforward MQTT bridge path.
**Cons:** Wi-Fi is a weaker unattended-infrastructure story than Ethernet, and the ESP32 gateway platform is less attractive than the nRF52 Ethernet variant for power and long-term simplicity.
**Best fit:** indoor bridge node when cabling is inconvenient and you still want gateway behavior.

### SenseCAP Solar Node

**Pros:** purpose-built around unattended solar relay duty, with a low-power nRF52 platform and a stronger off-grid story than most board-class devices.
**Cons:** this is better as a coverage extender than as the main staffed TOC node, and the enclosure/service path is less appealing than larger infrastructure hardware.
**Best fit:** off-grid repeater, ridge relay, or remote support node for the base.

### Heltec Mesh Node T114 + solar kit

**Pros:** a more practical outdoor Heltec path than a bare board because the official waterproof solar enclosure gives the T114 a real deployment story with removable cells and easier service access.
**Cons:** it still reads more like a well-supported kit than a polished infrastructure appliance, so the install quality depends more on the builder.
**Best fit:** budget-conscious outdoor relay or experimental base-support node.

### T-Beam Supreme

**Pros:** stronger feature depth than the simpler T-Beam variants, with GPS, removable 18650 power, and antenna flexibility that make it usable for indoor bases or vehicle nodes.
**Cons:** it is still a hobbyist board product rather than a fixed-node appliance, so enclosure, weather resistance, and cable-management quality are your problem.
**Best fit:** vehicle node, indoor base experiment, or temporary fixed install for power users.

### T-Beam S3-Core

**Pros:** broad availability, removable-cell practicality, and a familiar Meshtastic ecosystem make it an easy low-friction platform for indoor or temporary fixed use.
**Cons:** same board-class deployment limits as the Supreme, but with a thinner feature and packaging story.
**Best fit:** starter base node, vehicle node, or temporary router where simplicity matters more than polish.

### GAT562 30s Kit

**Pros:** more interesting as a fixed or vehicle relay than as a handheld because the higher-power positioning and replaceable-cell shell make it easier to justify as an experimental infrastructure node.
**Cons:** public RF transparency, connector detail, and power-path confidence are still too thin for a strong no-drama recommendation, especially around sustained high-power use.
**Best fit:** experimental relay, temporary fixed node, or vehicle install for users who accept meaningful caveats.

<https://hexaspot.com/blogs/news/maximise-your-meshtastic-range-the-complete-eu868-antenna-guide>
