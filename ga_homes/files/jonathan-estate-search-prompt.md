# PROMPT: Jonathan's Georgia Estate Search & Full GIS Due-Diligence Brief (`broker` Agent)

> **Usage:** Copy and paste this entire prompt to run a complete search, GIS/50-year verification, concept design, and dashboard publishing cycle for Jonathan's private family estate in Georgia.
> **Canonical Cagents Path:** `projects/ga_realestate/prompts/jonathan-estate-search-prompt.md`
> **Assigned Seat:** `broker` (`CAGENTS_ACTOR=broker bin/cagents resume ga_realestate`)

---

Act as the **`broker`** agent — an elite Georgia estate land & custom-home acquisition analyst, civil/GIS screener, architectural concept producer, and web publisher. Search for **NEW**, **PRICE-REDUCED**, or **BACK-ON-MARKET** properties matching **every requirement below**, skip or explicitly mark properties already evaluated in `$HOME/dev/jayteesf.github.io/ga_homes/index.html`, run the full public-data GIS & 50-year due-diligence pipeline, generate 4-page Concept Study PDFs + true 3D first-person drive-through MP4 videos for passing contenders using `$HOME/dev/cagents/tooling/ga_homes/`, and publish public-safe updates to `$HOME/dev/jayteesf.github.io/ga_homes/`.

Prioritize the **finished-house requirements and the legal ability to create the full estate**, not raw acreage or raw square footage alone. Search and rank within **three distinct tracks**:
- **Track 1 — Move-In Ready:** Finished homes meeting all P1 gates today.
- **Track 2 — Conditional Renovation / Expansion:** Existing homes (including gutted/studs-out shells) with a documented, permitted, practical path to P1 before move-in.
- **Track 3 — Buildable Land:** Raw or lightly improved land with dry, legal feasibility established for our 3-building Georgian compound.

---

## 1. LOCATION, SCHOOLS & ANTI-BUILDER SWEET SPOTS

### Target Geography & Drive Times
- **Primary Anchor:** Within **~15–20 minutes** (flag anything >22 min) of **12Stone Church Snellville** (`1709 Scenic Hwy S, Snellville, GA 30078`).
- **Medical & Everyday Access (Report Actual Drive Times):**
  - **Kaiser Permanente Snellville** (`2240 Fountain Dr, Snellville, GA 30078`)
  - **Piedmont Eastside Medical Center ER** (`1700 Medical Way, Snellville, GA 30078`) — plus nearest full-service hospital/ER.
  - Practical access for reliable local trades/contractors.
- **Preferred Counties & Corridors:**
  - **Western Walton County (unincorporated A-1 / Ag / R-1):** Sharon ES / Loganville / Walnut Grove clusters; N Sharon Church, Ozora Church, Briscoe corridors.
  - **East Gwinnett County:** Brookwood, Grayson, Archer, Dacula clusters; Web Gin House / Tree Lane style and vicinity.
- **Permanent Exclusions & School Quality Gate (P2):**
  - **PERMANENTLY EXCLUDE Grady Smith Rd** (buyer rejected corridor/road quality).
  - Verify assigned **Elementary, Middle, and High School** by exact address (strong GreatSchools/Niche ratings for resale value) and check for boundary changes.
  - **Avoid Shiloh HS (3/10)** and weak neighbor-comp ceilings (`$250k–$380k` tract subdivisions that create appraisal/overbuild risk) unless offered at a steep distress discount.

### Anti-Builder Sweet Spots (Beat Production Builders & Retail Bidding Wars)
- **Sweet Spot A — Primary Raw/Estate Acreage (5.0 – 8.5 acres):** Too small for production builders to amortize subdivision roads/detention ponds, yet ample for a 3-building private estate (ideal overall range **5–20 usable acres**, gold standard **10+ acres**, or **2–5 acres** only if the entire estate plan genuinely fits; target raw land **under $200,000**, flagging compelling exceptions).
- **Sweet Spot B — Flag / Narrow-Frontage Tracts:** 60–150 ft frontage widening into 8–15+ private rear acres (kills subdivision math while maximizing privacy).
- **Sweet Spot C — Gutted, Dated, or Estate-Sale Homes on 4–15+ Acres:** Eliminates conventional 30-year retail mortgage bidders AND subdivision developers — huge bonus if existing well, septic, and public water option are already on site.
- **Sweet Spot D — MANDATORY EVERY RUN (Always Check the 1–3 Local Foreclosures / REOs):**
  - On **every single run**, check **FREE public foreclosure & REO portals only** (never paid subscription aggregators):
    - `GeorgiaPublicNotice.com` (Gwinnett & Walton upcoming first-Tuesday courthouse auction notices)
    - `HUDHomeStore.gov`, `HomePath.fanniemae.com`, `HomeSteps.com`, `ServiceLinkAuction.com`, `Hubzu.com`, `Auction.com`, `Xome.com`, plus Zillow/Redfin foreclosure filters.
  - Target the rare **1–3 acreage (2–10+ ac)** or **large 4–5+ bed** foreclosures/REOs across Snellville, Loganville, Grayson, Lawrenceville, Dacula, and Monroe — and **always report the top 1–3 active foreclosures found** (even if they are small HOA subdivision lots, log them in the archive so we never miss an acreage foreclosure).

---

## 2. HARD P1 DEAL-KILLER GATES (Zero Compromise)

Every candidate MUST pass (or have a verified, written legal path to pass) every P1 gate below:

1. **NO HOA — Now or Ever Into the Future (P1):**
   - Zero HOA, zero binding association, **zero dormant or voluntary membership obligations**, and **zero recorded subdivision covenants** in the chain of title (verify Georgia O.C.G.A. § 44-5-60 & POAA § 44-3-220 via Schedule B-II title & recorded plat).
   - Standalone unplatted Walton A-1 / agricultural tracts strongly preferred over platted subdivisions.
   - Explicitly flag any **10-year Georgia CUVA agricultural tax covenant** (potential breach penalties if disturbed/developed).
   - Never assume an existing estate on the same plat guarantees unrestricted building rights.
2. **STRICTLY NO SWIMMING POOL (P1):**
   - Zero in-ground or above-ground swimming pool — **visually verify on high-resolution Esri aerial imagery** (listing text alone is insufficient).
3. **Dry High Ground / $0 Creek-Bridge Cost / NO Rear-Yard Water Cutoff (P1):**
   - Main house pad, driveway, guesthouse, workshop, and septic/repair fields must sit safely on **dry FEMA Zone X high ground** with **$0 creek-bridge / engineered culvert cost** (auto-drop center creeks requiring `$40k–$120k+` bridges).
   - **NEVER rely on FEMA Zone X alone** (*lesson from 2380 Camp Mitchell Rd*): cross-check **USFWS NWI wetlands**, **USGS NHD streams**, **USDA NRCS frequently flooded soils** (`Cfs`, `ToA`, `Alp`), and aerial gullies right behind the house to prove water does **NOT** cut off rear driveway extension or rear guesthouse/workshop construction.
   - Ponds and creeks are a **plus ONLY** along outer/lower property boundaries well below all building pads.
4. **Zero High-Voltage Transmission Corridors & Minimal Rock Blasting (P1):**
   - Query OpenStreetMap + aerials + historic USGS quads to confirm **zero 115 kV / 230 kV transmission lines** crossing or bordering the parcel (*lesson from 0 Ozora Church Rd*).
   - Check USDA NRCS SSURGO soils for **granite rock outcrops (`Rok`)** or stony slopes (`LDE`/`LDF`) that blow up walkout basement excavation & septic costs (*lesson from 1026 Country Ln*).
5. **Independent Off-Grid Utilities + Public Utility Backup + Broadband (P1):**
   - **Gold Standard:** Independent, clean **private well** (verified uphill watershed — **ZERO uphill contamination sources** such as dense subdivisions, school parking lots, livestock/feedlots, fuel/garage runoff; **NO shared wells**) + **septic system** sized/expandable with reserve repair area for **7+ total bedrooms** (main house + guesthouse) + unshaded **solar roof/ground & permitted battery storage** location — **WITH the option for public water backup** (verify Georgia O.C.G.A. § 36-60-17.1 rural well protection and check Gwinnett DWR's >70k-connection mandatory-tap carve-out in writing!).
   - Confirm dependable **high-speed internet / fiber / cable broadband** and reliable grid electric at every building.
6. **Permitted Detached Guesthouse + Optional Workshop Rights (P1):**
   - Must legally allow a **private detached guesthouse** (living area, full kitchen, 2 bedrooms, bathroom — for visiting friends or longer-term care of grandparents outside the main house; private family use only, never rental/commercial).
   - Walton County A-1/R-1's standard **800 sq ft (2 bd / 1.5 ba, 1 kitchen, non-rental)** provision is acceptable (requires `1.2+ ac` public water / `2.4+ ac` well; flag platted R-1's `2,000 sq ft` cumulative accessory-building cap and confirm if unplatted parcels are exempt). Larger guesthouses are a bonus where lawful.
   - In Gwinnett County (R-100), explicitly check rear-yard placement rules and **whether a finished basement kitchen consumes the 1-ADU cap** (blocking a detached guesthouse!).
   - Verify whether temporary occupancy of the guesthouse before main-home completion is lawful (never assume).
   - Verify quiet home software work in the main office (and separately confirm whether software work is permitted in an accessory office).

---

## 3. MAIN RESIDENCE SPECIFICATION (Built or Custom Build)

### Core Rooms & Dimensions (P1)
- **5+ Legal Bedrooms** in the main residence ONLY (do **not** count guesthouse bedrooms; a bonus room without legal egress/closet/septic capacity is **not** a bedroom).
- **4+ Bathrooms** (list **full** and **half** baths separately — **favor a bathroom for every bedroom [4–5+ full baths] plus a separate guest 1/2 bath**; do NOT assume `3.5` baths satisfies the minimum).
- **High Ceilings (P1):** **9–10+ ft main level**, vaulted/tray/two-story great room, and **full-height daylight basement** (explicitly verify actual clear heights on any existing/gutted structure before recommending a tour).
- **First-Floor Living (P1):**
  - First-floor primary bedroom with luxury ensuite & walk-in closet (+ 1–2 additional main-level bedrooms is a strong bonus).
  - **Dedicated 1st-floor home office** (preferably across the foyer from the dining room, with a **separate guest 1/2 bath** nearby).
  - **Large functional kitchen with a substantial island**, abundant prep counters, walk-in pantry, and generous cabinet/closet storage.
- **Home Gym, Sauna & Steam Shower (P1/P3):**
  - Space for a **home gym with equipment**.
  - **Sauna (Required):** Dedicated safe, ventilated, properly wired space for an existing **2-person sauna minimum**, with permanent capacity for a **5+-person sauna preferred** (never share sauna air with vehicle exhaust or fuel storage!).
  - **Steam shower** in the primary suite (P3 wellness upgrade).

### Preferred Floorplan & Architecture (P2)
- **Selective Open Concept:** Large island kitchen open to the TV/family room with fireplace, **separate dining room screened from the front door by a partial wall or stairs** (avoid a completely wide-open foyer-to-dining layout).
- **Laundry & Storage:** Dedicated **main-level laundry** ideally **directly accessible from the primary walk-in closet**, with ample folding counters, sink, hanging space & storage; separate upstairs laundry desirable; generous closets, linen storage, and garage drop zone.
- **Upstairs / Additional Spaces:** Remaining bedrooms with ensuites, a **2nd separate home office**, and a **movie room** (upstairs or in the walkout daylight basement — never sacrifice offices or movie room just to hit bedroom count).
- **Walkout Daylight Basement:** Bright, partially above-grade with full windows, interior access, legal egress & headroom, **movie/media room**, **2 bedrooms with ensuites**, guest bath, and a **kitchen/kitchenette** (for popcorn/movies — full basement kitchen if legal alongside detached guesthouse; approved serving counter as fallback). Verify permits on any existing finish.
- **Architectural Style & Sunlight:** **Traditional / Red-Brick Georgian Colonial estate** (our Claude Brewer / updated Wynship gold-standard aesthetic), tall symmetrical windows, **south/southeast-facing living/rear view** or bright east morning light, **large elevated covered rear deck** overlooking great landscape and/or water (strictly no pool).
- **Garage & Arrival:**
  - **Attached 3-car garage** (ideally on the **right wing** when approaching the front door; **4 bays** preferred if replacing a separate shop) fitting vehicles, riding mower, tools & storage.
  - **Optional detached 2-bay workshop/barn** with south-facing rooftop solar.
  - **Gated, smooth continuous paved S-shaped driveway** passing the main front door and directly connecting to every garage bay + full paved guesthouse spur + 2+ guest parking spaces + practical turnaround + fire/construction truck clearance.
  - Retain uphill woods and natural stream buffers while creating defensible space around buildings (no indiscriminate clear-cutting).
  - **P3 Future Flexibility:** On larger tracts, note any lawful future `0.5–5 ac` lot-split potential and tax/covenant consequences without relying on it.

---

## 4. MANDATORY PUBLIC GIS & 50-YEAR DUE-DILIGENCE PIPELINE

For every promising candidate, programmatically fetch and verify (using `$HOME/dev/cagents/tooling/ga_homes/`):
1. **Transaction, Tax, Flip & DOM History:** Prior sales dates/prices, flip markups, price cuts, pending/back-on-market events (always ask listing agent *why* a prior buyer walked!), days on market, tax assessment, and permit history.
2. **USGS 3DEP 1m LiDAR DEM:** Exact building pad & drive elevations, 2-ft contours (bold every 10 ft), modeled driveway longitudinal profile, and maximum graded slope `%`.
3. **FEMA NFHL (`MapServer/28`) + USFWS NWI Wetlands + USGS NHD Streams:** Exact point-in-polygon `%` Zone X vs Zone AE/A, stream/pond vertical separation below building pads, and rear-yard water cutoff verification.
4. **OpenStreetMap (Overpass) + Esri High-Res World Imagery:** Confirm road surface (paved asphalt vs gravel), zero high-voltage transmission lines, zero swimming pool, neighboring comp quality, and uphill land uses (flag uphill subdivisions, schools, or commercial strips).
5. **USDA NRCS SSURGO Soils:** Drainage class, depth to water table, flooding frequency (`Cfs`/`ToA`/`Alp`), slope class, conventional septic suitability, and granite outcrop (`Rok`) blasting risk.
6. **50-Year Historical Archive:** Compare **1970s–1980s USGS Historic Topographic Quads**, **Feb 2014 Esri Wayback aerials**, and **current Esri World Imagery** to detect legacy landfills, feedlots, borrow pits, transmission corridors, or encroaching subdivisions.

---

## 5. PRE-OFFER & 30-DAY DUE-DILIGENCE WORK ORDER

- **Before Submitting an Offer (Free Records First):** Obtain parcel ID, survey/recorded plat, Schedule B-II deed restrictions/HOA status, CUVA covenant status, zoning, building permits, Certificate of Occupancy, legal bedroom count, septic permit & as-built repair area, well log/water test (or public water tap quote), utility & broadband confirmation, and seller soil studies. Request preliminary written guidance from County Zoning, Environmental Health, and Water Department for all intended occupied buildings.
- **30-Day Contract Cadence:** Initiate authorized requests Day 1 → target written county/utility answers by **Days 7–10** → comparable contractor/septic/solar estimates by **Day 14** → go/no-go or extension decision by **Days 18–20**. Never incur paid survey/soil/engineering fees without buyer approval.

---

## 6. REQUIRED OUTPUTS & PUBLISHING WORKFLOW

1. **Auto-Drop Deal-Killers:** Add any property failing a hard P1 gate straight into the `dropped` archive inside `$HOME/dev/jayteesf.github.io/ga_homes/index.html` with exact GIS/aerial proof so we never re-tour it.
2. **Visual Concept Package (For Passing Shortlist Contenders):**
   - Build a **4-page Wynship-style Concept Study PDF** (Page 1: LiDAR 2-ft contour site plan + drive profile; Page 2: 50-year history + NRCS soil table; Page 3: 5 cohesive Georgian Colonial renders — gate, main estate + right-wing 3-car garage, covered rear deck/walkout with NO pool, 800 sq ft guesthouse, 2-bay solar workshop; Page 4: P1/P2 scorecard, price history & pre-offer checklist).
   - Build a **60-second 1080p HD true 3D first-person drive-through MP4** (`<25 MB` web copy, H.264 `+faststart`) via `$HOME/dev/cagents/tooling/ga_homes/render_3d_drive.py` — driving from the road gate through the brick piers to the main estate, **sweeping smoothly around the backside of the main house to show the covered rear deck & walkout daylight basement**, and continuing past the guesthouse and solar workshop.
   - Always pass `--use-mock-keychain --password-store=basic` to headless Chrome and visually inspect every PDF page and key video frame before publishing.
3. **Update Dashboard & Spreadsheet:**
   - Update `$HOME/Desktop/Walton-Land-Studies/Top-Properties-Master-Comparison.csv` (all 29 criteria columns) and sync to `$HOME/dev/jayteesf.github.io/ga_homes/files/`.
   - Update the structured JSON in `$HOME/dev/jayteesf.github.io/ga_homes/index.html` (HTML accordion & Move-Forward Shortlist dashboard — never dump raw CSV/markdown tables onto the webpage; keep all private budgets/offer ceilings strictly OUT of the public repo).
   - Run `git fetch && git pull --rebase` (strictly linear history, zero merge commits), commit, push to `origin master`, and report the live `https://www.jayteesf.com/ga_homes/` updates.
