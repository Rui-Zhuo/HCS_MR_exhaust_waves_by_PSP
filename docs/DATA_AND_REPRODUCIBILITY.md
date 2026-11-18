# Data and reproducibility

## Raw PSP products

The analysis reads Common Data Format (CDF) files from three mission products. The expected variables are:

| Product | Variables used |
| --- | --- |
| FIELDS L2 MAG RTN | `epoch_mag_RTN`, `psp_fld_l2_mag_RTN` |
| SWEAP SPC L3 ion moments | `Epoch`, `vp_moment_RTN`, `np_moment`, `sc_pos_HCI`, `sc_vel_HCI` |
| SWEAP SPI L3 moments (instrument frame) | `Epoch`, `VEL`, `ROTMAT_SC_INST`, `DENS` |

Use the exact CDF release versions encoded in the filenames when reproducing the published workflow. The repository does not redistribute raw mission data.

Official access points:

- [NASA SPDF FIELDS MAG RTN archive](https://spdf.gsfc.nasa.gov/pub/data/psp/fields/l2/mag_rtn/)
- [NASA SPDF PSP archive](https://spdf.gsfc.nasa.gov/pub/data/psp/)
- [PSP SWEAP data user guide](https://spdf.gsfc.nasa.gov/pub/data/psp/sweap/sweap_data_user_guide.pdf)

## Derived case directory contract

Each event has its own directory under `HCS_ANALYSIS_ROOT`, for example `20210429-2/`.

| File | Shape/orientation | Producer/consumer |
| --- | --- | --- |
| `freq.csv` | frequency × 1 | polarization script → statistics |
| `theta_k_B0_inside.csv` / `theta_k_B0_outside.csv` | frequency × time | polarization script → propagation-angle statistics |
| `PSD_ratio_inside.csv` / `PSD_ratio_outside.csv` | frequency × time | polarization script → magnetic-compressibility statistics |
| `cc_inside.csv` / `cc_outside.csv` | frequency × time | polarization script → `CC(|B|, N_p)` statistics |
| `period.csv` | period × 1 | external phase-differencing workflow → phase-speed statistics |
| `Vphase_inside.csv` / `Vphase_outside.csv` | time × period | external phase-differencing workflow → `V_ph/V_A` statistics |
| `theta_Vph_b0_inside.csv` / `theta_Vph_b0_outside.csv` | time × period | external phase-differencing workflow → phase-speed-angle statistics |

## Reproducibility boundary

The repository can reproduce the wavelet/SVD polarization, magnetic compressibility, density–magnetic-field correlation, and their supplied statistical visualizations after the listed PSP products are installed. The phase-differencing producer used for `Vphase_*` and `theta_Vph_b0_*` is absent from the historical repository snapshot. The two phase-speed statistics scripts are retained because they are part of the published analysis chain, but they require those precomputed inputs.

No stochastic algorithms are used. Numerical results can still vary slightly with MATLAB/Wavelet Toolbox versions, CDF reprocessing versions, and floating-point implementation.

## Local archive and organization

The existing research archive can remain at `F:\Project\HCS_MR_exhaust_waves_by_PSP\RESULT`. Set `HCS_ANALYSIS_ROOT` to its `cases` subdirectory to use existing derived CSV products. Generated statistical figures and sign tables are written under `<analysis-root>/statistics`; older root-level sign tables can be copied into that subdirectory if needed.

`startup.m` configures MATLAB paths, and `configure_local.example.m` is a template for the ignored `configure_local.m`. Keep raw CDF files, large saved workspaces, presentation drafts, and exploratory results outside the tracked research-code distribution.

The phase-angle script defaults to statistical case 10 in per-event mode; the phase-speed/Alfvén-speed script defaults to case 1. Select `slt_freq=1` for their multi-event comparisons. Both require external phase-differencing products; the latter also reads raw CDF measurements. All raw-data entry points load both SPC and SPI before selecting the catalog instrument and require the external NASA SPDF MATLAB CDF reader.

The five README figures are extracted from the published PDF and are documented in `figures/README.md`. They are reference results, not a claim of successful regeneration. Local MATLAB tests were attempted during organization on 2026-11-18 but could not start because the installed license had expired (License Manager Error -10).
