# RI-MRI — B0 Field Measurement and Mapping

This subsystem measures the static magnetic field of the RI-MRI low-field Halbach magnet and generates three-dimensional field maps for homogeneity analysis and passive shimming. The measured field before shimming was approximately 61.2–61.5 mT.

## Hardware

- Hirst GM08 gaussmeter (analog output: 10 mV/mT).
- Honeywell SS495 ratiometric Hall sensor and temperature sensor.
- Arduino Uno and ADS1115 16-bit ADC.
- Low-noise LT1761 supply and second-order Sallen–Key Butterworth low-pass filter with MCP6002 amplifier.
- CNC router for automated three-dimensional sensor positioning.
- Planned upgrade: Olimex BB-ADS1262 ADC and ADA4522-2 precision amplifier.

## Measurement principle

The CNC positions the sensor on a predefined Cartesian grid. After a settling delay, the acquisition system averages voltage readings and records the coordinates, magnetic field sensor outputs, supply voltage, temperature signal and timestamp in a CSV file.

Supply voltage variations are compensated using the ratiometric Hall signal:

`Hall_ratio = V_Hall / V_supply`

Temperature drift is compensated using an experimentally determined coefficient:

`Hall_corrected = Hall_ratio - a * (V_temp - V_temp_ref)`

## Field mapping and shimming

| Cubic measurement volume | Points | Initial homogeneity (peak-to-peak) |
|---|---:|---:|
| 50 × 50 × 50 mm | 1331 | ~8000 ppm |
| 60 × 60 × 60 mm | 2197 | ~12000 ppm |
| 80 × 80 × 80 mm | 4913 | ~31000 ppm |

Spherical regions can be extracted from the Cartesian field maps. The resulting data are used as input for passive shimming optimization with 8 × 8 × 8 mm coarse shim magnets and 3 × 3 × 3 mm fine shim magnets.

## Important considerations

- Minimize sensor noise, supply fluctuations and temperature drift.
- Maintain consistent sensor orientation, positioning and settling time.
- Use reference measurements to monitor field drift during long mapping runs.
- Verify ADC and analog front-end stability independently. Bench tests indicated that the GM08 analog output was a significant source of fluctuations.
- Distinguish cubic and spherical measurement volumes when reporting homogeneity.
- Validate simulated shimming improvements with physical field measurements.

The target final field homogeneity is approximately 500–1000 ppm. This is a design goal, not a confirmed measurement.
