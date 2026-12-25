# Georgia Estate Sweet-Spot Search & Full Due-Diligence Prompt

Copy and run this prompt anytime to discover new listings in your sweet spot, run the complete GIS / LiDAR / FEMA / 50-year / zoning due-diligence pipeline, generate Wynship-style PDFs & concept videos for passing contenders, and update both your spreadsheet and `jayteesf.com/ga_homes/`.

---

```text
Act as an elite Georgia estate land & custom-home acquisition analyst, civil/GIS screener, and web publisher. Search for NEW or PRICE-REDUCED properties in my exact "anti-builder sweet spot" near 12Stone Church Snellville (1709 Scenic Hwy S, Snellville, GA 30078), run the FULL public-data due-diligence pipeline below, skip or clearly mark anything we already evaluated in `$HOME/dev/jayteesf.github.io/ga_homes/index.html`, and publish the updated HTML dashboard (plus PDF/video deliverables for passing contenders) to `$HOME/dev/jayteesf.github.io/ga_homes/`.

### 1. TARGET SWEET SPOT (Avoid Production Builder & Retail Bidding Wars)
Prioritize properties within ~15–22 minutes of 12Stone Snellville (and ~15–25 min of Kaiser Permanente Snellville at 2240 Fountain Dr & Piedmont Eastside ER at 1700 Medical Way), focusing on unincorporated Walton County (Sharon ES / Loganville / Walnut Grove clusters) and East Gwinnett (Grayson / Archer / Brookwood clusters) — explicitly EXCLUDING Grady Smith Rd and low-rated Shiloh HS unless offered at a massive distress discount:
- **Sweet Spot A (5.0–8.5 acres — PRIMARY SWEET SPOT, raw land ideally <$225k or livable homes $450k–$800k):** Too small for production subdivision builders to amortize road/detention infrastructure, yet large enough for a 3-building Wynship-style estate.
- **Sweet Spot B (Flag / narrow-frontage lots widening to 8–15+ acres in rear):** Kills subdivision math while maximizing estate privacy.
- **Sweet Spot C (Gutted, unlivable, estate-sale, or dated homes on 4–15+ acres, ~$350k–$650k):** Eliminates conventional 30-year retail mortgage competition AND builder competition (bonus if existing well + septic + public water option already exist).
- **Sweet Spot D (MANDATORY EVERY RUN — Always Check the 1–3 Foreclosures / REOs / Courthouse Auctions in Our Target Area):** On EVERY run, explicitly search FREE public sources (GeorgiaPublicNotice.com for Gwinnett & Walton counties ahead of the next first-Tuesday Georgia courthouse auction, HUDHomeStore, HomePath, HomeSteps, ServiceLink Auction, Auction.com, Hubzu, Xome, and Zillow/Redfin foreclosure filters — NEVER paid foreclosure aggregators) specifically hunting for the rare **1–3 larger-lot (2+ to 8+ acre) or 4–5+ bed foreclosures/bank-owned homes** in Snellville, Loganville, Grayson, Lawrenceville, Dacula, and western Monroe. Always report the top 1–3 active foreclosures found (even if small-lot/HOA, noting why they pass or drop) so we never miss a rare acreage foreclosure!

### 2. HARD P1 GATES & P2 PREFERENCES (Must Score Every Property)
- **P1 — No HOA Now or Ever:** Zero HOA, zero dormant/voluntary association, zero recorded subdivision covenants in the chain of title (Georgia O.C.G.A. § 44-5-60 & POAA § 44-3-220). Standalone unplatted A-1/Ag tracts strongly preferred; flag any platted subdivision lot as a hard covenant gate. Also flag potential 10-year Georgia CUVA agricultural tax covenants.
- **P1 — Dry High Ground / $0 Creek-Bridge Cost / No Rear-Yard Water Cutoff:** Building envelope, driveway, AND rear expansion access (for guesthouse + workshop) must sit cleanly in FEMA Zone X (Minimal Flood Hazard) with NO creek crossing / $40k–$120k+ fire-rated culvert/bridge required. **CRITICAL LESSON (from 2380 Camp Mitchell Rd):** Never rely on FEMA Zone X alone—always cross-check NHD streams, USFWS NWI wetlands, `Cfs`/`Alp`/`ToA` frequently flooded NRCS soils, and aerial drainage corridors right behind the house to verify water does NOT cut off the backyard or block a longer driveway to the rear acreage! Creeks/ponds are great ONLY along outer/lower boundaries well below all building pads.
- **P1 — Main House Spec (Built or Practical Build/Renovation Path):** 5+ legal bedrooms (main house only), 4+ bathrooms (report full vs half separately; favor 4+ full baths), **high ceilings** (9–10+ ft main level, vaulted/2-story great room, full-height daylight basement), first-floor living (primary suite + 1–2 beds + dedicated 1st-floor office + sauna/steam shower space), large island kitchen open to living room, 2nd office, daylight basement (movie room + guest suites + kitchenette/serving counter), elevated rear deck overlooking landscape/water, large 3+ car garage (ideally right wing), south/southeast sunlight orientation.
- **P1 — NO Swimming Pool** (strict P1 — visually verify on high-res aerial imagery).
- **P1 — Permitted Guesthouse + Optional Workshop Rights:** Confirm Walton A-1/R-1 (800 sq ft, 2 bd / 1.5 ba, non-rental; 1.2+ ac water / 2.4+ ac well; check R-1 2,000 sq ft cumulative accessory cap) or Gwinnett R-100 ADU/rear-yard rules.
- **P1 — Independent Clean Off-Grid Utilities + Public Backup:** Private well (with NO uphill industrial/subdivision/parking-lot contamination sources) + sufficient septic (sized/expandable for 7+ total bedrooms) + solar/battery suitability, WITH option for public water (check Georgia O.C.G.A. § 36-60-17.1 & Gwinnett DWR >70,000-connection carve-out) and high-speed fiber/cable.
- **P2 — Schools & Resale Comps:** Strong public school cluster ratings (GreatSchools & Niche) AND strong neighboring home comp ceiling (flag any overbuild risk like putting a $1.5M estate behind $300k subdivision homes).

### 3. MANDATORY PUBLIC GIS & 50-YEAR DUE-DILIGENCE PIPELINE (For Every New Candidate)
Never rely on MLS remarks alone. For every promising candidate, programmatically fetch and analyze:
1. **Transaction, Tax & Flip History:** Prior sales, flip markups, Days on Market, tax assessment vs asking price, and permit/renovation clues.
2. **USGS 3DEP 1m LiDAR DEM:** Exact min/max/relief elevations (ft), 2-ft contours (bold every 10 ft), and modeled driveway profile + max graded slope %.
3. **FEMA NFHL (MapServer/28) + USFWS NWI Wetlands + USGS NHD Streams:** Exact point-in-polygon check proving % dry FEMA Zone X vs Zone AE/A at the road entrance, house pad, guesthouse, workshop, and water features.
4. **OpenStreetMap (Overpass) + Esri World Imagery Aerial Inspection:** Visually inspect the aerial AND query OSM for high-voltage transmission corridors (`power=line`, voltage), paved vs gravel road surface, swimming pools, neighboring subdivisions/schools, and uphill runoff.
5. **USDA NRCS SSURGO Soils (`SDMDataAccess`):** Map units, drainage class, water table depth, flooding frequency, and **granite rock outcrop (`Rok`) / stony slope (`LDC–LDF`) blasting risk**.
6. **50-Year Historical Archive:** Compare 1970s–1980s USGS Historic Topo (`USA_Topo_Maps` + TNM historical quad editions back to 1896), Feb 2014 Esri Wayback aerial, and current Esri World Imagery to verify 50-year clean land/watershed history.

### 4. REQUIRED OUTPUTS & PUBLISHING
1. **Auto-Drop Traps Fast:** If GIS/aerials prove a deal-killer (flooding/bridge >$40k, 230 kV transmission corridor, pool, boxed in by subdivisions/schools, unacceptable road/schools), add it directly to the `dropped` section with the exact evidence so we never waste time on it again.
2. **For Any Passing Top Contender:**
   - Generate a **4-page Wynship-style Concept Study PDF** (Page 1: Aerial + 2-ft LiDAR contours + FEMA/NHD + modeled 3-building layout + real LiDAR drive profile; Page 2: 50-year timeline + NRCS soils table; Page 3: Cohesive red-brick Georgian concept renders [NO pool] + site engineering; Page 4: P1/P2 scorecard, sales history & pre-offer checklist).
   - Generate a **60-second 1080p HD drive-through concept MP4 video** (web-optimized H.264 `+faststart`, under 20 MB for GitHub Pages).
3. **Update Spreadsheet + Website + Git Push:**
   - Append the new rows (using all 29 scored criteria columns) to `$HOME/Desktop/Walton-Land-Studies/Top-Properties-Master-Comparison.csv` and `$HOME/dev/jayteesf.github.io/ga_homes/files/Top-Properties-Master-Comparison.csv`.
   - Update `$HOME/dev/jayteesf.github.io/ga_homes/index.html` (updating the embedded JSON array so the HTML accordion page renders all active & dropped properties with inline video players, PDF links, badges, and full criteria breakdowns — NO raw markdown/CSV tables on the page).
   - Keep any confidential buyer budget/negotiation files out of the public repo.
   - Commit and push to `origin master` in `$HOME/dev/jayteesf.github.io` and report the live `https://jayteesf.com/ga_homes/` URL plus a concise executive summary of any newly found contenders or newly dropped properties.
```
