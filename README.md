# Tail-Sitter VTOL UAV – Aircraft Design & Simulation

A simulation-based conceptual design and preliminary performance analysis of a four-motor Tail-Sitter Vertical Take-Off and Landing (VTOL) Unmanned Aerial Vehicle (UAV).

## 1. Project Overview

This project focuses on designing a Tail-Sitter VTOL UAV capable of vertical take-off and landing while transitioning into forward horizontal flight for cruising.

The work involves conceptual aircraft configuration, aerodynamic analysis, aircraft sizing, propulsion estimation, battery sizing, mission simulation, transition analysis, and geometric clearance evaluation.

The primary objective is to investigate the feasibility of a compact VTOL aircraft configuration through numerical modelling and simulation.

## 2. Design Specifications

| Parameter | Design Value |
|---|---:|
| Aircraft Configuration | Four-Motor Tail-Sitter VTOL |
| Wingspan | 1.72 m |
| Wing Area | 0.3698 m² |
| Aspect Ratio | 8.0 |
| Fuselage Length | 0.90 m |
| Propeller Diameter | 0.356 m |
| Number of Motors | 4 |
| Proposed Payload | 1 kg |
| Target Mission Range | 5 km |
| Estimated Baseline Mass | 3.47 kg |
| Design Cruise Speed | 15 m/s |

*Note: Mass and performance values are preliminary design estimates, not experimentally verified measurements.*

## 3. Tools and Technologies

- **MATLAB:** Aircraft sizing, performance calculations, propulsion estimation, battery analysis, mission simulation, transition modelling, geometric clearance analysis, and visualization.
- **XFLR5:** Preliminary airfoil analysis and aerodynamic polar comparison.
- **NACA Airfoils:** NACA 0012, NACA 2412, and NACA 4412.

## 4. Project Methodology

The project follows these major stages:

1. **Conceptual Design:** Selection of a four-motor tail-sitter configuration and preliminary aircraft geometry.
2. **Aircraft Sizing:** Estimation of wingspan, wing area, aspect ratio, aircraft mass, and wing loading.
3. **Aerodynamic Analysis:** Comparison of NACA airfoils using XFLR5 and evaluation of lift, drag, and pitching moment characteristics.
4. **Propulsion and Battery Sizing:** Estimation of thrust requirements, thrust-to-weight ratio, power requirements, and battery capacity.
5. **Performance Analysis:** Evaluation of cruise performance, lift coefficient, drag, and stall speed.
6. **Transition Simulation:** Preliminary numerical modelling of the transition from vertical to forward flight.
7. **Geometric Clearance Analysis:** Evaluation of motor, propeller, wing, fuselage, and tail clearances.
8. **Mission Analysis:** Estimation of mission duration based on assumed flight phases and cruise speed.

## 5. Simulation Results

The preliminary MATLAB analysis produced the following estimates:

| Parameter | Estimated Result |
|---|---:|
| Baseline Aircraft Mass | 3.47 kg |
| Cruise Speed | 15 m/s |
| Total Design Thrust | 61.27 N |
| Thrust-to-Weight Ratio | 1.80 |
| Estimated Cruise Drag | 2.40 N |
| Stall Speed | 11.19 m/s |
| Battery Configuration | 6S, 5000 mAh |
| Nominal Battery Energy | 111 Wh |
| Estimated Mission Duration | 6.56 minutes |

*These are preliminary simulation outputs based on design assumptions. Actual aircraft performance and mission endurance require further validation.*

## 6. Project Visualizations

The repository includes MATLAB-generated conceptual aircraft models, engineering views, clearance analysis, transition simulation plots, and XFLR5 aerodynamic analysis figures.

## 7. Repository Structure

```text
Tail_sitter_VTOL_UAV/
│
├── Aerodynamic_Analysis/
│   ├── Airfoil_Comparison.png
│   ├── Airfoil_Comparison_Results.mat
│   ├── compare_airfoils.m
│   ├── cruise_airfoil_comparison.m
│   ├── inspect_polar.m
│   └── NACA airfoil polar data files
│
├── Graphs/
│   ├── 01_Aircraft_Geometry.png
│   ├── 02_Cruise_Performance.png
│   ├── 03_Motor_Thrust.png
│   ├── 04_Thrust_Weight_Ratio.png
│   ├── 05_Mission_Timeline.png
│   ├── 06_Transition_Summary.png
│   ├── 07_Clearance_Analysis.png
│   ├── 08_Battery_Analysis.png
│   └── VTOL_Plot_Data.mat
│
├── MATLAB/
│   ├── VTOL_3DConcept.m
│   ├── VTOL_Final_Analysis.m
│   ├── VTOL_Final_Design.m
│   ├── VTOL_Results_Plots.m
│   ├── VTOL_Tail_Clearance.m
│   ├── aircraft_sizing.m
│   ├── aerodynamic_model_validation.m
│   ├── airfoil_analysis.m
│   ├── design_wing.m
│   ├── motor_control_allocation.m
│   ├── motor_geometry_optimization.m
│   ├── performance_analysis.m
│   ├── propulsion_battery_sizing.m
│   ├── pusher_propeller_clearance.m
│   ├── tail_sitter_6state_sim.m
│   ├── tail_sitter_corrected_transition.m
│   ├── tail_sitter_transition_sim.m
│   ├── transition_performance_analysis.m
│   ├── vtol_mission_simulation.m
│   └── Simulation result files (.mat) and figures (.fig)
│
├── Report/
│   └── Tail_Sitter_VTOL_Internship_Report.pdf
│
├── Results/
│   ├── Corrected_Transition_Results.png
│   ├── Pusher_Propeller_Clearance.png
│   ├── VTOL_3D_Isometric.png
│   ├── VTOL_Engineering_Views.png
│   ├── VTOL_Final_Design.png
│   ├── VTOL_TailSitter_Configurations.png
│   └── VTOL_Tail_Clearance.png
│
├── XFLR5/
│   ├── NACA 2412.dat
│   ├── VTOL_Airfoil_Analysis.xfl
│   └── VTOL_Main_Wing_DEsign.xfl
│
├── .gitignore
└── README.md
```

## 8. Repository Contents

- **Aerodynamic_Analysis:** Airfoil comparison scripts, aerodynamic polar data, and analysis results.
- **Graphs:** MATLAB-generated plots showing aircraft geometry, cruise performance, thrust, mission timeline, transition, clearance, and battery analysis.
- **MATLAB:** Aircraft design, sizing, propulsion, performance, motor geometry, control allocation, transition, and mission simulation scripts.
- **Report:** Final internship project report in PDF format.
- **Results:** Aircraft conceptual models, engineering views, transition results, and geometric clearance visualizations.
- **XFLR5:** Airfoil geometry and XFLR5 project files for aerodynamic analysis.

## 9. Current Project Status

**Completed:**
- Preliminary four-motor tail-sitter conceptual design.
- MATLAB-based aircraft sizing and performance analysis.
- Preliminary XFLR5 airfoil comparison.
- Propulsion and battery estimation.
- Mission and transition simulations.
- Motor and propeller geometric clearance analysis.
- Engineering visualizations and result plots.

**Future Work:**
- Detailed Computational Fluid Dynamics (CFD) analysis.
- Structural analysis and Finite Element Analysis (FEA).
- Improved transition dynamics and flight-control modelling.
- Physical prototype development.
- Hardware integration and experimental flight testing.

## 10. Limitations

This project represents a preliminary simulation-based engineering study. It does not yet include a flight-tested prototype, validated full-scale aerodynamic model, detailed structural validation, or experimentally verified endurance. The estimated mission duration and battery performance require further energy-budget validation.

## 11. Acknowledgements

Developed as part of an aircraft and UAV design internship/workshop, focusing on VTOL aircraft configuration, aerodynamic analysis, and simulation-based engineering.

---

**Project Title:** Tail-Sitter VTOL UAV – Aircraft Design & Simulation  
**Domain:** Aerospace Engineering | UAV Design | VTOL Systems | Aircraft Simulation
