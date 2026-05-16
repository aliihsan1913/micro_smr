# Micro Molten Salt Reactor — Conceptual Design

A conceptual design of a compact thorium-based molten salt reactor (MSR), developed through real Monte Carlo neutronics simulation, thermal-hydraulic analysis, and parametric CAD design.

## Key Results

| Parameter | Value |
|-----------|-------|
| k-effective (OpenMC) | 1.006 ± 0.003 |
| Thermal power | 100 kWth |
| Net electrical output | 25.9 kWe |
| System efficiency | 25.9% |
| Reactor core size | Ø49 cm × 37 cm |
| Total system footprint | ~1.5 m × 2 m |
| Total system mass | 2.77 metric tons |
| Passive SCRAM time | 61 seconds |

## What's in this repo

- `simulation/` — OpenMC Monte Carlo neutronics simulation (Python)
- `analysis/` — Thermal-hydraulic, safety, and sizing calculations (Python)
- `cad/` — Parametric CAD files for all 11 components (OpenSCAD)
- `brief/` — Full technical brief (PDF)

## Tools used

- [OpenMC](https://openmc.org) — Monte Carlo particle transport (MIT/ANL)
- ENDF/B-VIII.0 nuclear data library
- OpenSCAD — parametric CAD
- Google Colab — simulation environment

## About

This project explores the physical lower bound of molten salt reactor miniaturisation. The term "backyard nuclear reactor" is used conceptually — challenging the existing nuclear power paradigm through rigorous simulation.

 
**Contact:** aliihsansahin1913@gmail.com  
