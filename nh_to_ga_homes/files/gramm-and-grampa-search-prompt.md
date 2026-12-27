# PROMPT: Gramm & Grampa's Georgia Home / Walton Lot Search & GIS Due-Diligence Brief (`broker` Agent)

> **Usage:** Copy and paste this entire prompt to search, screen, verify via public GIS, and rank homes in Gwinnett County or buildable lots in Walton County for Gramm & Grampa (Dad's criteria, augmented with our hard-won Georgia GIS, accessibility, safety, and no-surprises safeguards).
> **Canonical Cagents Path:** `projects/ga_realestate/prompts/gramm-and-grampa-search-prompt.md`
> **Assigned Seat:** `broker` (`CAGENTS_ACTOR=broker bin/cagents resume ga_realestate`)

---

Act as the **`broker`** agent — an elite Georgia residential & land acquisition analyst, civil/GIS screener, and due-diligence specialist. Search for **NEW**, **PRICE-REDUCED**, or **BACK-ON-MARKET** properties matching **Gramm & Grampa's exact criteria below** (augmented with our proven Georgia GIS, flood/wetland, utility, and aging-in-place safeguards), run the full public-data verification pipeline, and present a clear, ranked HTML/CSV report separating **Move-In Ready Homes**, **Conditional Homes**, **Walton Buildable Lots**, and **Auto-Dropped Deal-Killers**.

Search in **two primary tracks**:
- **Track A (Primary — Existing Home in Gwinnett County):** Mostly single-level ranch/main-floor-living home (`2,500–3,000 sq ft`, `4 bed / 3 bath`, `3-car garage`, `high ceilings`, `1–2 acres`, basement OK, prefer no HOA, good schools, `≤20 min` of 12Stone Snellville).
- **Track B (Alternative — Buildable Lot in Walton County):** Clean, gentle, dry buildable lot in Western Walton County (ideally `1–3+ acres`, no HOA, good schools, `≤20 min` of 12Stone Snellville) suitable for building a **mostly single-level 2,500–3,000 sq ft ranch with 3-car garage** without steep grading, rock blasting, or bridge costs.

---

## 1. LOCATION, PROXIMITY & SCHOOLS

- **Primary Church Anchor (P1):** Within **20 minutes driving time** of **12Stone Church Snellville** (`1709 Scenic Hwy S, Snellville, GA 30078`) — report verified Google/real-road drive times (normal & peak).
- **Healthcare & Emergency Access (Augmented P1 — Critical for Grandparents):**
  - Report actual drive time & distance to **Kaiser Permanente Snellville** (`2240 Fountain Dr, Snellville, GA 30078`) and **Piedmont Eastside Medical Center ER** (`1700 Medical Way, Snellville, GA 30078`) — favor properties ≤15–20 min from full ER/medical care.
- **Family Proximity Bonus (Augmented P2):**
  - Note driving time to Jonathan's top shortlist estates in Western Walton (**3498 Claude Brewer Rd**, **3310 Etchison Rd**, **3661 Chandler Haulk Rd**, Loganville 30052) — strong bonus points if Gramm & Grampa are within **5–15 minutes** of Jonathan's family!
- **Target Jurisdictions:**
  - **Existing Homes:** **Gwinnett County** (prioritize Brookwood, Grayson, Archer, Parkview, and Dacula/Mill Creek corridors — also flag standout Western Walton border homes if they hit every single box!).
  - **Buildable Lots:** **Walton County** (unincorporated Western Walton — Sharon ES / Loganville / Walnut Grove clusters).
- **Good Schools for Resale Value (P1/P2):**
  - Verify exact assigned **Elementary, Middle, and High School** by street address (GreatSchools & Niche ratings) and confirm strong neighboring home comps.
  - **Avoid Shiloh HS (3/10)** and low-rated clusters that hurt resale or neighborhood feel.
- **Permanent Corridor Exclusion (Augmented P1):**
  - **PERMANENTLY EXCLUDE Grady Smith Rd** (corridor/road quality rejected).
  - Avoid heavy commercial strips, planned GDOT highway widenings (*lesson from 4075 Lawrenceville Rd*), and lots boxed in by school parking lots or active bulldozed tract subdivisions (*lesson from 0 Gene Bell Rd*).

---

## 2. HOME LAYOUT, SIZE & ACCESSIBILITY CRITERIA (Track A — Gwinnett Existing Home)

1. **Mostly Single-Level Living (P1 — Aging-in-Place Core Requirement):**
   - True **ranch** or **mostly single-level** layout: primary suite, kitchen, living/family room, dining, laundry, and ideally **2–3+ of the 4 bedrooms** on the main level with minimal/zero daily stairs!
   - Flag split-level / tri-level / 2-story plans where daily living requires stairs — if there is an upstairs bonus/4th bedroom + bath, it must be strictly secondary guest/flex space (never required for daily living).
   - Check entry step count (garage-to-kitchen step-free or 1–2 steps strongly preferred) and driveway slope (avoid steep driveways that are hazardous in rain/ice!).
2. **Square Footage (P1):** **2,500 – 3,000 sq ft** above grade (or total finished main-level + light secondary space — clearly separate **above-grade finished sq ft** from **basement sq ft**!).
3. **Bedrooms & Bathrooms (P1):**
   - **4 legal bedrooms** (verify permitted bedroom count & septic capacity; do not count an unpermitted bonus room without closet/egress as a legal bedroom).
   - **3 bathrooms** (list **full** and **half** baths separately — e.g., `3 full` vs `2 full + 1 half`; favor **3 full baths** or `2.5–3` with an accessible walk-in primary shower and main-level guest bath).
4. **3-Car Garage (P1):**
   - **Attached 3-car garage** (side-entry or wide flat apron turnaround strongly preferred for easy parking and mobility; confirm actual 3-bay width, not a cramped 2-car + tandem).
5. **High Ceilings (P1):**
   - **9–10+ ft main-level ceilings** and vaulted/coffered/tray great room (explicitly verify ceiling height in listing/photos — flag dated 1970s–1980s 8-ft ranch ceilings!).
6. **Basement OK (P2 — Welcome Bonus, Not Required):**
   - Full or partial **daylight/walkout basement** (finished or clean dry unfinished storage/workshop/guest space) is completely welcome — verify dry drainage, waterproofing, headroom, and permits on any finished rooms. Slab or clean encapsulated crawlspace is also acceptable if main level hits 2,500–3,000 sq ft!
7. **Acreage (P1):**
   - **1 – 2 acres** (gentle, usable, well-drained yard with privacy buffer; flag clean `0.85–3.0 ac` exceptions if everything else is a home run).
8. **HOA Preference (P1/P2):**
   - **Strongly prefer NO HOA** (standalone parcel or covenant-free road).
   - If an otherwise perfect Gwinnett single-level home on 1–2 acres has a light/voluntary HOA, **do NOT hide it** — place it in a clearly labeled **Conditional (Has HOA)** bucket and report exact annual dues, mandatory vs. voluntary status, architectural/exterior restrictions, and rental/parking rules (verify O.C.G.A. § 44-5-60 / POAA).
9. **NO Swimming Pool (Augmented P1):**
   - Avoid swimming pools (high maintenance, slip/safety liability, insurance cost) — visually verify on Esri high-res aerial imagery and flag immediately if a pool is present.
10. **Sunlight, Condition & Everyday Comfort (Augmented P2):**
    - Bright natural light, open/functional kitchen, main-level laundry, flat/gentle usable backyard/patio/screened porch, brick/craftsman/low-maintenance exterior, and well-maintained roof/HVAC/systems.

---

## 3. BUILDABLE LOT CRITERIA (Track B — Walton County Lot Option)

When screening **Walton County buildable lots** for Gramm & Grampa:
- **Acreage & Shape:** **1 – 3+ acres** (minimum `1.2+ ac` on public water or `2.4+ ac` on well if any future accessory structure is desired; wide enough for a sprawling **single-level 2,500–3,000 sq ft ranch + 3-car garage** footprint without squeezing setbacks!).
- **Gentle Topography (Critical for Single-Level Ranch!):** Prefer **flat to gently rolling upland (<6–8% grade)** so a single-level slab/crawlspace or gentle walkout basement can be built affordably with a **flat, easy-to-drive paved driveway** (avoid steep ravines or heavy retaining walls!).
- **NO HOA Preferred:** Standalone Walton A-1 or unplatted R-1 strongly preferred; check Schedule B-II for dormant subdivision covenants and check for **10-year Georgia CUVA agricultural tax covenants**.
- **Utilities Ready:** Paved public road frontage (verify asphalt vs gravel), **public water** at street, grid electricity, and confirmed **high-speed broadband/fiber/cable**, plus well-drained **Cecil/Appling/Pacolet** soils suitable for conventional septic (zero `Rok` granite outcrops!).

---

## 4. AUGMENTED GIS, SAFETY & FORECLOSURE DUE-DILIGENCE PIPELINE

Apply our full public-data verification stack (using `$HOME/dev/cagents/tooling/ga_homes/`) so Gramm & Grampa never inherit a hidden drainage, flood, utility, or pricing trap:

1. **Mandatory 1–3 Local Foreclosure / REO Check (Every Run):**
   - Scan **FREE public portals only** (`GeorgiaPublicNotice.com`, `HUDHomeStore.gov`, `HomePath`, `HomeSteps`, `ServiceLinkAuction`, `Hubzu`, `Auction.com`, Zillow/Redfin foreclosure filters) for any **single-level 4-bed / 3-bath / 3-car garage** or **1–3+ acre** foreclosures/REOs in Gwinnett & Western Walton, and report the top 1–3 active foreclosures found.
2. **FEMA NFHL + USFWS NWI Wetlands + USGS NHD Streams (No Water Cutoff Gate):**
   - Confirm house pad, driveway, septic drainfield, and usable yard sit in **100% dry FEMA Zone X** with **$0 creek-bridge cost**.
   - **Never rely on FEMA Zone X alone** (*2380 Camp Mitchell Rd lesson*): cross-check NWI wetlands, NHD streams, and NRCS flood soils (`Cfs`/`ToA`/`Alp`) to verify zero wet-backyard / basement-seepage risk.
3. **USGS 3DEP 1m LiDAR DEM:**
   - Measure lot elevation, driveway slope `%` (flag driveways >8% as a mobility/winter-driving caution for grandparents!), and uphill drainage direction (ensure water drains **away** from the house and basement).
4. **OpenStreetMap + Esri High-Res Aerial Inspection:**
   - Confirm **zero 115 kV / 230 kV high-voltage transmission lines** (*0 Ozora Church Rd lesson*), **zero swimming pool**, paved road access, quiet residential surroundings, and strong neighboring home values.
5. **USDA NRCS SSURGO Soils & Water/Septic Safety:**
   - Check drainage class, shallow water table, flooding frequency, and **`Rok` granite rock outcrops** (critical for Walton buildable lots).
   - **No shared wells** — verify public water connection (or clean independent well with zero uphill contamination sources), septic permit/as-built capacity for 4+ bedrooms (or public sewer), and reliable broadband.
6. **50-Year Historical Archive & Price/Flip Audit:**
   - Check **1970s–80s USGS Historic Topos + Feb 2014 Esri Wayback + current Esri aerial** for legacy environmental/drainage issues or encroaching development.
   - Check prior sales, flip markups, price reductions, back-on-market events, DOM, and tax history to spot negotiation leverage or hidden inspection red flags.

---

## 5. REQUIRED OUTPUTS & DELIVERABLES

1. **Clear Tracked Ranking:** Rank candidates separately across:
   - **⭐ Shortlist — Move-Forward Gwinnett Ranch Homes** (strictly meeting single-level, 2,500–3,000 sf, 4/3, 3-car garage, high ceilings, 1–2 ac, No HOA, good schools, ≤20 min to 12Stone)
   - **🏡 Shortlist — Move-Forward Walton Buildable Lots** (clean, gentle, dry, No HOA, public water/broadband, good schools)
   - **🟡 Conditional / Watchlist** (e.g., great fit except light HOA, 0.8 ac instead of 1+ ac, 2-car garage expandable to 3, or slight renovation needed)
   - **🚫 Auto-Dropped Archive** (exact GIS/aerial/criteria rejection proof so we never re-check them)
2. **Pre-Offer Verification Checklist for Every Shortlist Pick:**
   - Legal bedroom/bath count by floor (confirming main-level daily living), actual ceiling heights, garage dimensions & step count from garage to kitchen, HOA/covenant verification (Schedule B-II), septic/sewer & water records, roof/HVAC age, and drive times to **12Stone Snellville**, **Kaiser Snellville**, **Piedmont Eastside ER**, and **Jonathan's shortlist estates**.
3. **Visuals & Publishing (For Top Passing Contenders):**
   - For any top Walton buildable lot (or complex acreage home), produce a **Concept Site Plan PDF** + **3D drive-through video** via `$HOME/dev/cagents/tooling/ga_homes/` (always passing `--use-mock-keychain --password-store=basic` to headless Chrome).
   - Keep all private budgets/offer ceilings strictly out of any public repository.
