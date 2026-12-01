# Oblique Compressible Waves in PSP Reconnection Exhausts

![Conceptual side view of heliospheric current-sheet reconnection, contrasting counter-streaming strahl in the main event with dropout in separate events](figures/hcs_reconnection_summary.png)

*Conceptual synthesis of the article, not to scale. The main event combines an antisunward jet with counter-streaming strahl, motivating the inferred neighboring-X-line, closed-field geometry. The separate lower panel contrasts strahl dropout on fields disconnected from the Sun in other events; dropout does not mean that all electrons are absent. Gold arrows summarize the inferred oblique wave propagation from exhaust edges toward the center and outward. [Scientific basis and generation details](figures/README.md#conceptual-summary-illustration).*

MATLAB research code for investigating waves in magnetic-reconnection exhausts embedded in the inner heliospheric current sheet (HCS), using Parker Solar Probe (PSP) FIELDS and SWEAP observations. A detailed Encounter 8 event and a comparison of 12 events from Encounters 5, 6, and 8 reveal enhanced compressibility and predominantly oblique wave propagation inside the exhausts.

Associated article: **Rui Zhuo et al., “Oblique Compressible Waves in the Reconnection Exhaust Region Embedded in the Inner Heliospheric Current Sheet Observed by Parker Solar Probe,” The Astrophysical Journal 969, 47 (2024).** [Open-access PDF](paper/Zhuo_et_al_2024_ApJ_969_47.pdf) · [DOI: 10.3847/1538-4357/ad4bd9](https://doi.org/10.3847/1538-4357/ad4bd9)

## Scientific workflow

1. **Select reconnection intervals.** Use the event catalog to identify exhaust and background intervals and the selected SWEAP instrument. Examine magnetic-field and velocity variations in their event context.
2. **Prepare measurements.** Read FIELDS and SWEAP CDF products, transform spacecraft velocity into RTN as needed, mask invalid samples, and interpolate magnetic field, velocity, and density onto a common nominal 0.5-second grid.
3. **Resolve wave properties.** Apply the complex Morlet wavelet transform and magnetic SVD to estimate the unsigned wavevector direction. Calculate the parallel magnetic-power fraction and magnetic-magnitude/density wavelet correlation.
4. **Compare exhaust and background.** Export frequency-by-time matrices separately for the inside and outside intervals. Compare their distributions across 12 events near a chosen frequency; phase-velocity statistics additionally require external precomputed products.
5. **Interpret the observations.** Relate compressibility and propagation angles to the reconnecting magnetic geometry. Possible wave branches are discussed in the paper; a single diagnostic does not uniquely identify the mode.

## Repository layout

```text
HCS_MR_exhaust_waves_by_PSP/           # Local checkout: CODE/
├── plot_polarization_relationship.m  # Single-event analysis
├── startup.m                        # MATLAB path setup
├── configure_local.example.m        # Local configuration template
├── +hcs/                            # Shared MATLAB package
│   ├── case_catalog.m               # Event intervals and instruments
│   ├── default_config.m             # Paths and analysis defaults
│   └── *.m                          # Constants and utilities
├── statistics/                      # Six statistical plotting scripts
├── tests/test_core.m                # Portable helper tests
├── figures/                         # Summary schematic, published figures, and provenance
├── paper/                           # Open-access publication PDF
├── references/paper.bib              # Article citation
├── CITATION.cff                     # GitHub citation metadata
├── docs/DATA_AND_REPRODUCIBILITY.md  # Input/output contracts
└── .github/workflows/matlab-tests.yml
```

Raw data (`data/`), generated results (`outputs/`), temporary files (`tmp/`), and private `configure_local.m` are ignored by Git. The external local `RESULT` archive can be used directly through configuration without moving or uploading it.

## Requirements

- MATLAB R2022a or newer; the existing CI workflow targets R2022a.
- Wavelet Toolbox (`cwtfilterbank`, `wt`).
- Parallel Computing Toolbox for the retained `parfor` loops.
- NASA SPDF CDF MATLAB reader (`spdfcdfinfo`, `spdfcdfread`), installed on the MATLAB path. It is not bundled here; see [NASA CDF software](https://cdf.gsfc.nasa.gov/html/sw_and_docs.html).
- PSP FIELDS L2 MAG RTN and SWEAP L3 SPC/SPI CDF files for analysis from raw measurements.

No Python environment is required for the MATLAB analysis. No random sampling is used.

## Data and configuration

Download applicable dates from the [NASA SPDF PSP archive](https://spdf.gsfc.nasa.gov/pub/data/psp/), arranged as `DATA_ROOT/Encounter 5/`, `Encounter 6/`, and `Encounter 8/`.

| Product | Expected filename |
| --- | --- |
| FIELDS MAG RTN | `psp_fld_l2_mag_rtn_YYYYMMDDHH_v02.cdf` (HH = 00, 06, 12, 18) |
| SWEAP SPC moments | `psp_swp_spc_l3i_YYYYMMDD_v02.cdf` |
| SWEAP SPI instrument-frame moments | `psp_swp_spi_sf00_l3_mom_inst_YYYYMMDD_v03.cdf` |

The entry point loads both SPC and SPI files before selecting the catalog instrument. Preserve these product versions for the historical workflow; raw CDF data and the complete local result archive are not redistributed.

Open MATLAB in the repository root (`CODE` locally), run `startup`, and copy `configure_local.example.m` to `configure_local.m`. Edit and run that private copy, or set paths directly:

```matlab
startup
setenv('HCS_PSP_DATA_ROOT', 'D:\data\PSP');
setenv('HCS_ANALYSIS_ROOT', 'D:\results\HCS_MR_exhaust_waves\cases');
setenv('HCS_SAVE_OUTPUTS', 'true');
```

For the existing local archive, use `F:\Project\HCS_MR_exhaust_waves_by_PSP\RESULT\cases` as `HCS_ANALYSIS_ROOT`. Defaults are `data/PSP` and `outputs/cases`, with saving disabled. Statistical plots and sign tables use `<analysis-root>/statistics/`.

1. Set `case_index` (1–12) and `time_period` in the entry point. Mode `0` shows the overview; `1` analyzes the exhaust; `2` analyzes the background.
2. Run modes `1` and `2` separately with saving enabled to generate paired CSV files. Repeat for the catalog before multi-event statistics.
3. Run a statistics script. `slt_freq=1` compares events near the selected frequency; `0` uses per-event mode, with single-case defaults retained in the two phase-velocity scripts.

```matlab
run('plot_polarization_relationship.m')
run('statistics/statistics_of_theta_k_B0.m')
run('statistics/statistics_of_PSD_ratio.m')
run('statistics/statistics_of_cc_B_N.m')
```

`hcs.statistics_case_order` maps catalog events 3 and 4 into statistical panel order. See [Data and reproducibility](docs/DATA_AND_REPRODUCIBILITY.md) for CDF variables, CSV orientations, and required phase-speed inputs.

### Validation and reproducibility limits

```matlab
results = runtests('tests');
assertSuccess(results)
```

The supplied tests cover portable helpers, not the full scientific pipeline. During the November 2026 organization, local MATLAB execution was blocked by an expired license (License Manager Error -10); numerical tests and figure regeneration were not completed locally. The existing [GitHub workflow](.github/workflows/matlab-tests.yml) runs the helper tests.

The upstream electromagnetic/phase-differencing producer of `Vphase_*` and `theta_Vph_b0_*` is absent from this snapshot. Those statistical scripts require precomputed files. Historical numerical conventions, including local-field smoothing and nominal interpolation cadence, are retained; repository organization is not an independent reproduction of the article.

## Code functionality

### Analysis and statistical scripts

| File | Functionality |
| --- | --- |
| [plot_polarization_relationship.m](plot_polarization_relationship.m) | Loads a catalog event and computes wavelet/SVD polarization, magnetic compressibility, and density–magnetic correlation diagnostics. It plots an overview or exports inside/outside matrices, using local helpers for transforms, projections, and plotting. |
| [statistics_of_theta_k_B0.m](statistics/statistics_of_theta_k_B0.m) | Compares folded wavevector angles over 0–90 degrees. It plots per-event or multi-event distributions and can export signs of differences in means and moments about 90 degrees. |
| [statistics_of_PSD_ratio.m](statistics/statistics_of_PSD_ratio.m) | Compares parallel-to-trace magnetic-power fractions inside and outside each exhaust. It plots frequency-selected distributions and can export signs of mean differences. |
| [statistics_of_cc_B_N.m](statistics/statistics_of_cc_B_N.m) | Compares normalized wavelet correlations of magnetic magnitude and proton density. It plots distributions and summarizes mean and moment differences for interpreting compressive fluctuations. |
| [statistics_of_theta_Vph_b0.m](statistics/statistics_of_theta_Vph_b0.m) | Consumes precomputed phase-velocity angles and periods to compare angles over 0–180 degrees. Per-event mode defaults to statistical case 10, while selected-frequency mode compares the catalog. |
| [statistics_of_Vph_div_Va.m](statistics/statistics_of_Vph_div_Va.m) | Combines precomputed phase speeds with raw magnetic field and density to calculate local Alfvén speeds and speed ratios. Per-event mode defaults to statistical case 1 and requires CDF data as well as derived products. |
| [plot_case_statistics.m](statistics/plot_case_statistics.m) | Displays an inside-minus-outside sign table with a frequency header and one row per event. It uses available event rows and historical frequency bins 21–37; select the desired table using `qual_dir`. |
| [startup.m](startup.m) | Adds the repository and statistical scripts to the MATLAB path. It loads no observations and runs no analysis. |
| [configure_local.example.m](configure_local.example.m) | Demonstrates the environment variables for input paths, output paths, and saving. Copy it to the ignored `configure_local.m` to keep machine-specific settings separate from source code. |

### Shared package and tests

| File | Functionality |
| --- | --- |
| [+hcs/case_catalog.m](+hcs/case_catalog.m) | Defines 12 event IDs, encounters, UTC intervals, and plasma instruments. It supplies the common event selection for analysis and statistical scripts. |
| [+hcs/default_config.m](+hcs/default_config.m) | Resolves project-relative defaults and environment overrides. It supplies sampling, plotting-frequency bounds, and the saving flag. |
| [+hcs/event_epochs.m](+hcs/event_epochs.m) | Converts catalog date/time strings to MATLAB serial dates. It returns overview, exhaust, and background boundaries for interval selection. |
| [+hcs/hci_to_rtn.m](+hcs/hci_to_rtn.m) | Builds an RTN basis from spacecraft position and rotates HCI vectors into it. The entry point uses this transformation for spacecraft velocity corrections. |
| [+hcs/constants.m](+hcs/constants.m) | Collects magnetic permeability, proton mass, and the Alfvén-speed unit conversion. Centralizing these values makes physical units easier to inspect. |
| [+hcs/nearest_frequency_index.m](+hcs/nearest_frequency_index.m) | Finds the available frequency bin nearest a target value. It returns both the index and actual frequency for correctly labeling plots. |
| [+hcs/central_moment.m](+hcs/central_moment.m) | Computes moments about a supplied reference with the historical `n-1` normalization. The reference need not be the sample mean; fewer than two samples raise an error. |
| [+hcs/statistics_case_order.m](+hcs/statistics_case_order.m) | Maps catalog events to statistical panel order. It swaps catalog events 3 and 4 while retaining all 12 events. |
| [+hcs/ensure_directory.m](+hcs/ensure_directory.m) | Creates missing output directories before writing. Existing directories are reused. |
| [tests/test_core.m](tests/test_core.m) | Tests catalog uniqueness, UTC boundaries, coordinate rotation, frequency selection, and sample moments without mission data. These helper tests do not validate the published wave results. |

## Related publication and citation

[Public repository PDF](paper/Zhuo_et_al_2024_ApJ_969_47.pdf) · [Publisher PDF](https://iopscience.iop.org/article/10.3847/1538-4357/ad4bd9/pdf) · [DOI](https://doi.org/10.3847/1538-4357/ad4bd9) · [BibTeX file](references/paper.bib) · [GitHub citation metadata](CITATION.cff)

Please cite the associated article when using this work.

**MLA**

Zhuo, Rui, et al. “Oblique Compressible Waves in the Reconnection Exhaust Region Embedded in the Inner Heliospheric Current Sheet Observed by Parker Solar Probe.” *The Astrophysical Journal*, vol. 969, no. 1, 2024, article 47. https://doi.org/10.3847/1538-4357/ad4bd9.

**BibTeX**

```bibtex
@article{Zhuo2024Oblique,
  author  = {Zhuo, Rui and He, Jiansen and Duan, Die and Zhu, Xingyu and Hou, Chuanpeng},
  title   = {Oblique Compressible Waves in the Reconnection Exhaust Region Embedded in the Inner Heliospheric Current Sheet Observed by Parker Solar Probe},
  journal = {The Astrophysical Journal},
  year    = {2024},
  volume  = {969},
  number  = {1},
  pages   = {47},
  doi     = {10.3847/1538-4357/ad4bd9},
  url     = {https://iopscience.iop.org/article/10.3847/1538-4357/ad4bd9}
}
```

The article and extracted figures are available under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), as stated in the publication. Attribution: Rui Zhuo, Jiansen He, Die Duan, Xingyu Zhu, and Chuanpeng Hou; article title, journal citation, and DOI above. No software license has been assigned to the code; the publication license does not automatically apply to source code.

## Acknowledgments

We thank the NASA Parker Solar Probe mission and the FIELDS and SWEAP teams for their observations, and NASA SPDF/CDAWeb for data access. The article acknowledges support for the Peking University work from NSFC, NKRDPC, and CNSA under grants 42174194, 42241118, 2021YFA0718600, 2022YFF0503800, 42150105, 42204166, D050106, and D050103.

## Key figures

These five figures are extracted directly from the published PDF. They show the published reference results, not a newly executed analysis; see [provenance and attribution](figures/README.md).

**Figure 1 — Event overview.** Magnetic-field, plasma, and electron measurements establish the Encounter 8 reconnection-exhaust context.

![Published Figure 1: event overview](figures/figure_01_event_overview.jpg)

**Figure 2 — Wave diagnostics.** Trace magnetic power, parallel-power fraction, and wavevector angle distinguish the exhaust from its background. Magnetic SVD leaves a 180-degree directional ambiguity, so the displayed angle spans 0–90 degrees.

![Published Figure 2: wave diagnostics](figures/figure_02_wave_diagnostics.jpg)

**Figure 5 — Physical interpretation.** Reconnecting field geometry and the PSP trajectory provide context for the inferred wave propagation pattern.

![Published Figure 5: reconnection geometry](figures/figure_05_reconnection_geometry.jpg)

**Figure 6 — Compressibility across 12 events.** Parallel-to-trace magnetic power distributions compare the background and exhaust near 0.1 Hz.

![Published Figure 6: compressibility statistics](figures/figure_06_compressibility_statistics.jpg)

**Figure 7 — Propagation across 12 events.** The angle distributions show the prevalence of quasi-perpendicular propagation inside the exhausts. Refer to the original captions for color conventions; historical local plot exports may use different colors.

![Published Figure 7: propagation statistics](figures/figure_07_propagation_statistics.jpg)
