# Local Labor Market Effects of the US Clean Air Act

**Author:** Dana C. Andersen (Department of Economics, University of Alberta)
**Status:** Under review (submitted to *Environmental and Resource Economics*, May 2026)
**Contact:** [dca@ualberta.ca](mailto:dca@ualberta.ca)

## Paper

This paper estimates the reduced-form employment effects of all major post-1990
revisions to the National Ambient Air Quality Standards (NAAQS) under the US
Clean Air Act Amendments. Using county-level employment data from the County
Business Patterns and an event-study design, the paper estimates the
employment effects of new nonattainment designations associated with each
revision. Because nonattainment counties are systematically dissimilar to
control counties, the empirical strategy combines propensity score matching
with difference-in-differences (DD) to estimate the average treatment effect
on the treated (ATT) of NAAQS nonattainment on employment. Across reforms,
average employment effects are small in magnitude — most under two percent in
absolute value — with some reforms producing positive employment effects and
others negative. Within reforms, treatment effects are heterogeneous: more
negative in counties with lower predicted dirty-employment growth and more
positive in counties with higher predicted clean-employment growth.

## Replication

This repository hosts the code and metadata for the replication package. A
**full replication package — including data construction, intermediate panels,
and analysis code with detailed instructions — will be released at
publication**. The replication code is currently being prepared and organized
for public release; what is committed here is a representative scaffold of the
analysis pipeline, not the full set of scripts.

### Data

The primary employment data come from the **County Business Patterns (CBP)**,
in the imputed form prepared and made publicly available by Eckert, Fort,
Schott, and Yang (2020). The EFSY imputed CBP files are downloaded
programmatically from <http://fpeckert.me/cbp/> by `code/01_import_cbp.do`
and require no restricted-data agreement.

Additional public data sources used in the analysis:

- **EPA NAAQS designations** — nonattainment status by county and pollutant,
  from the EPA Green Book.
- **EPA AQS pollution monitor data** — for pre-period pollution exposure
  measures.
- **BLS LAUS** — county-level labor force and unemployment.
- **EPA National Emissions Inventory (NEI)** — for industry pollution
  intensity weights used in robustness exercises.

No proprietary, restricted-use, or confidential data are required to replicate
the headline results.

### Code

The repository's `code/` directory currently contains:

- `01_import_cbp.do` — downloads and assembles the EFSY imputed CBP panel,
  harmonizing across SIC77, SIC87, and NAICS classifications onto a common
  NAICS 2012 basis.
- `02_analysis_matching_dd.do` — top-level driver for the matching +
  event-study DD estimation across the five major post-1990 NAAQS revisions
  (8-hour Ozone 1997 and 2008; PM-10 1987; PM-2.5 1997 and 2006).

The full replication package will additionally include:

- Cleaning code for AQS, NAAQS designations, NEI, and BLS LAUS data
- Matching subroutines and balance diagnostics
- Treatment-effect heterogeneity scripts (predicted dirty/clean employment
  growth splits)
- Robustness checks (alternative matching specifications, pre-period windows,
  industry definitions)
- Code to reproduce all figures and tables in the paper
- A top-level master script and an environment specification

### Software

Analysis is in **Stata 17+**. Required user-written packages include
`reghdfe`, `ftools`, `mmerge`, `mplotoffset`, `psmatch2`, and `estout`.

### Citation

If you use this code, please cite the paper. Citation will be updated upon
acceptance.

## Contact

Questions about the paper or the (forthcoming) full replication package:
Dana C. Andersen — [dca@ualberta.ca](mailto:dca@ualberta.ca).
