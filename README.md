# Waves in PSP Heliospheric Current-Sheet Reconnection Exhausts

[![MATLAB tests](https://github.com/Rui-Zhuo/HCS_MR_exhaust_waves_by_PSP/actions/workflows/matlab-tests.yml/badge.svg)](https://github.com/Rui-Zhuo/HCS_MR_exhaust_waves_by_PSP/actions/workflows/matlab-tests.yml)

MATLAB analysis code associated with the detection and statistical characterization of oblique compressible waves in magnetic-reconnection exhausts embedded in the inner heliospheric current sheet (HCS), using Parker Solar Probe (PSP) FIELDS and SWEAP observations.

## Associated publication

R. Zhuo, J. He, D. Duan, X. Zhu, and C. Hou, “Oblique Compressible Waves in the Reconnection Exhaust Region Embedded in the Inner Heliospheric Current Sheet Observed by Parker Solar Probe,” *The Astrophysical Journal*, **969**, 47 (2024). [Publisher page](https://iopscience.iop.org/article/10.3847/1538-4357/ad4bd9/meta) · [PDF](paper/Zhuo_et_al_2024_ApJ_969_47.pdf) · [BibTeX](references/paper.bib)

If this repository contributes to a publication, please cite the article above. GitHub-compatible citation metadata are also provided in [`CITATION.cff`](CITATION.cff).

## Repository layout

```text
+hcs/                               Shared configuration, event catalog, constants, and utilities
statistics/                         Multi-event statistical plotting scripts
tests/                              MATLAB unit tests for portable utilities
paper/                              Open-access associated article
references/                         BibTeX citation
plot_polarization_relationship.m   Single-event wave analysis entry point
```

## Requirements

- MATLAB R2022a or newer
- Wavelet Toolbox (`cwtfilterbank`, `wt`)
- Parallel Computing Toolbox (`parfor`; MATLAB can fall back to serial execution)
- PSP FIELDS L2 MAG RTN and SWEAP L3 SPC/SPI CDF products

The scripts use only MATLAB code; there is no Python environment or random number generation, so no seed is required.

## Data and configuration

Raw mission data are intentionally not committed. Download the applicable Encounter 5–8 products from NASA SPDF/CDAWeb and preserve the mission filenames expected by the scripts:

- `psp_fld_l2_mag_rtn_YYYYMMDDHH_v02.cdf`, with `HH = 00, 06, 12, 18`
- `psp_swp_spc_l3i_YYYYMMDD_v02.cdf`
- `psp_swp_spi_sf00_l3_mom_inst_YYYYMMDD_v03.cdf`

Arrange them as `DATA_ROOT/Encounter 5/`, `DATA_ROOT/Encounter 6/`, and `DATA_ROOT/Encounter 8/`. Dataset versions are part of the filenames because reprocessed mission products can differ.

Configure paths without editing tracked source files:

```matlab
setenv('HCS_PSP_DATA_ROOT', 'D:\data\PSP');
setenv('HCS_ANALYSIS_ROOT', 'D:\results\HCS_MR_exhaust_waves');
setenv('HCS_SAVE_OUTPUTS', 'true');
```

Unset variables fall back to `data/PSP` and `outputs/cases` inside the repository. Output writing is disabled by default. All 12 published event intervals and plasma-instrument selections are defined once in [`+hcs/case_catalog.m`](+hcs/case_catalog.m).

## Usage

1. Set the data and output roots as shown above.
2. In `plot_polarization_relationship.m`, select `case_index` (1–12) and `time_period` (`0`: overview, `1`: exhaust, `2`: background).
3. Run the script once for the desired interval. Saved derived products go to `HCS_ANALYSIS_ROOT/<event-id>/`.
4. Run scripts under `statistics/` after the required per-event CSV files exist.

```matlab
run('plot_polarization_relationship.m')
run('statistics/statistics_of_theta_k_B0.m')
run('statistics/statistics_of_PSD_ratio.m')
run('statistics/statistics_of_cc_B_N.m')
```

`statistics_of_theta_Vph_b0.m` and `statistics_of_Vph_div_Va.m` additionally consume phase-speed products (`period.csv`, `Vphase_*.csv`, and `theta_Vph_b0_*.csv`) produced by the phase-differencing workflow used for the paper; that upstream workflow is not present in this repository snapshot. See [`docs/DATA_AND_REPRODUCIBILITY.md`](docs/DATA_AND_REPRODUCIBILITY.md) for the complete input/output contract and current reproducibility boundary.

## Tests

```matlab
addpath(pwd)
results = runtests('tests');
assertSuccess(results)
```

Tests cover the event catalog, UTC interval conversion, HCI-to-RTN rotation, nearest-frequency selection, and central-moment utility. Full end-to-end validation requires the external PSP CDF files and derived phase-speed products.

## License and reuse

The included article is distributed under the Creative Commons Attribution 4.0 license, as stated in the article. No software license has yet been assigned to the source code; absent an explicit license, standard copyright restrictions apply.

## Acknowledgments

We acknowledge the NASA Parker Solar Probe mission, the FIELDS team, and the SWEAP team for use of their data.
