# Gradient Amplifier and Feedback Controller

This subsystem provides closed-loop current control for the three MRI gradient coils (Gx, Gy and Gz) of the RI-MRI low-field scanner.

## Gradient Power Amplifier

The amplifier is designed to drive inductive gradient coils with bipolar current, providing accurate and reproducible magnetic field gradients.

### Design targets

-   Output voltage: approximately ±30 V (60 Vpp)
-   Maximum output current: ±10 A
-   Four-quadrant operation
-   Independent current control for each gradient axis
-   Current measurement using a 22 mΩ, 50 W Kelvin-connected shunt

## Feedback Controller

The feedback controller compares the requested gradient current with the measured coil current and adjusts the power amplifier input to minimize the current error. The objective is stable, linear current control with fast settling and low noise.

## Red Pitaya ADC/DAC Interface

The ADC/DAC interface connects the gradient controller to the Red Pitaya MRI control platform. It provides gradient setpoint conversion and current feedback acquisition, with precision voltage references and analog signal conditioning.

-   16-bit ADC/DAC interface (design target) ADS8331/AD5686
-   REF5025 and REF5050 precision voltage references
-   Four independent gradient channels
-   Gradient waveform generation and current monitoring
-   It uses commercial grade audio amp output stage (In my case Yamaha V-650)

## Functional Block Diagram

``` mermaid
flowchart LR
    RP[Red Pitaya] --> DAC[DAC]
    DAC --> CTRL[Feedback Controller]
    CTRL --> AMP[Power Amplifier]
    AMP --> COIL[Gradient Coil]
    COIL --> SHUNT[Current Shunt]
    SHUNT --> SENSE[Signal Conditioning]
    SENSE --> CTRL
    SENSE --> ADC[ADC]
    ADC --> RP
```

## Development Status

Under development. Output current, bandwidth, stability, thermal performance and protection functions require experimental validation with representative gradient coils.
