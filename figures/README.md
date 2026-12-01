# Figure provenance and scientific basis

The five JPEG images were extracted directly from the image streams embedded in `paper/Zhuo_et_al_2024_ApJ_969_47.pdf`. Labels, colors, and scientific content are unchanged. They are published reference results, not newly regenerated outputs.

| File | Article figure | PDF page |
| --- | --- | --- |
| figure_01_event_overview.jpg | 1 | 2 |
| figure_02_wave_diagnostics.jpg | 2 | 3 |
| figure_05_reconnection_geometry.jpg | 5 | 5 |
| figure_06_compressibility_statistics.jpg | 6 | 6 |
| figure_07_propagation_statistics.jpg | 7 | 7 |

Source: Rui Zhuo, Jiansen He, Die Duan, Xingyu Zhu, and Chuanpeng Hou. “Oblique Compressible Waves in the Reconnection Exhaust Region Embedded in the Inner Heliospheric Current Sheet Observed by Parker Solar Probe.” *The Astrophysical Journal* 969(1), 47 (2024). [DOI](https://doi.org/10.3847/1538-4357/ad4bd9). © 2024 The Author(s), published by the American Astronomical Society. Reused under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

See the original PDF for full captions. Its SHA-256 is `6059cc731f9a564efb4ac36a37ebe56e003c17209a6e7dc4400beca5ebff2698`, identical to the author's local publication copy.


## Conceptual summary illustration

`hcs_reconnection_summary.png` is a new AI-assisted conceptual illustration created for this repository on 2026-12-01 with the built-in OpenAI image-generation tool, using the article's Figure 5 as a scientific reference. It is not an original figure from the publication or a numerical simulation. The exact generation prompt is saved in `hcs_reconnection_summary.prompt.txt`.

Scientific constraints from the included article:

- Sections 2.1 and 2.4, Figures 1 and 5: the main 2021-04-29 event (08:14:30–08:28:00 UTC) combines counter-streaming strahl with an antisunward plasma jet. The authors infer a closed-field region between neighboring X-lines; the nearer-Sun primary/farther-Sun secondary assignment is tentative. The illustration is a schematic projection of that inference, not a solved global field topology.
- Sections 2.2–2.4, Figures 2–5: compressible waves propagate quasi-perpendicularly to the local field; the inferred propagation is from the exhaust edges toward its center and then outward with the jet. The detailed event has slow shocks at both exhaust boundaries.
- Table 1: events 1–9 have strahl dropout and are classified as disconnected from the Sun; events 10–12 have counter-streaming strahl and are classified as closed. These are separate observed cases. Table 1 includes both sunward and antisunward jets, so the lower comparison panel is not a universal jet-direction rule.
- Opposing magenta arrows represent field-aligned strahl beams, not bulk plasma flow. Strahl dropout denotes depleted directed suprathermal beams, not the disappearance of all electrons.

The conceptual illustration is distinct from the five extracted publication figures above. Cite Zhuo et al. (2024), DOI 10.3847/1538-4357/ad4bd9, for the underlying scientific interpretation.
