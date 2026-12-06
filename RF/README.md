# RI-MRI – RF Transmit/Receive Switch

## Overview

This RF transmit/receive (T/R) switch is adapted from the OCRA Tabletop MRI design for the RI-MRI low-field MRI scanner. It supports a shared RF transmit/receive coil at a nominal proton Larmor frequency of 2.55 MHz (B₀ ≈ 60 mT).

The circuit provides RF signal routing, receiver protection, RF power amplifier (RFPA) noise blanking and low-noise receive amplification.

## Operating principle

The circuit uses MA4P4001F-1091T PIN diodes and lumped-element quarter-wave (π) impedance transformers designed for a 50 Ω RF system.

- **Transmit mode:** D1 and D5 conduct, connecting the RFPA to the RF coil. D2 and D4 conduct, creating RF shorts that the π-networks transform into high impedances at their opposite ends. D2 protects the receiver input.
- **Receive mode:** The PIN diodes are reverse-biased, isolating the RFPA and allowing the NMR signal to reach the two-stage PHA-13LN low-noise amplifier (LNA).
- **RFPA noise blanking:** The additional D4/D5 switching stage reduces transmitter noise coupling into the receiver. J13 provides access to its auxiliary RF port. Its termination must be verified experimentally; an open port ideally transforms into a low RF impedance at the transmitter side during reception.

Both PIN-diode networks are controlled by TXgate through optocouplers and LT3092 constant-current bias circuits.

## Modifications to the original OCRA design

- **Low-frequency adaptation:** The main T/R and RFPA noise-blanking π-networks are dimensioned for approximately 2.55 MHz and 50 Ω operation.
- **PIN diodes:** MA4P4001F-1091T long-carrier-lifetime PIN diodes are selected for low-frequency RF switching.
- **Two-stage receive amplifier:** A second PHA-13LN amplification stage has been added to increase receiver gain. The stages are interconnected through an LC matching/filter network. Total gain, noise figure, stability and receiver dynamic range must be verified experimentally.
- **Control and power supplies:** The RI-MRI implementation uses 3.3 V TXgate logic, ±12 V PIN-diode driver supplies and a nominal 5 V LNA supply.

The original OCRA topology, including RFPA noise blanking and independent π-network test access, is retained. The frequency-specific component values and supply configuration describe the RI-MRI implementation; a complete component-by-component comparison with the original revision has not been performed.

## Interfaces

| Connector | Function |
|---|---|
| J8 | RFPA input (TX) |
| J9 | Shared RF coil (antenna) |
| J6 | Amplified receiver output (RX) |
| J10 | TXgate control input |
| J13 | Auxiliary RFPA noise-blanking port |
| J2 / J3 | Main π-network test ports |
| J11 / J5 | Noise-blanking π-network test ports |

## Design and commissioning considerations

- **π-network tuning:** For 50 Ω at 2.55 MHz, the ideal series inductance is approximately 3.12 µH and each shunt capacitance approximately 1.25 nF. Account for PCB and component parasitics.
- **Test jumpers:** R1, R2, R4 and R5 are 0 Ω resistors. Leave them unpopulated during independent π-network tuning with a VNA, then populate them for normal operation. Target approximately −90° transmission phase, low insertion loss and good impedance matching.
- **PIN diodes:** Verify forward bias current, reverse bias voltage, RF power handling, carrier lifetime and switching recovery time at the operating frequency.
- **Receiver protection:** Verify TX-to-RX isolation and maximum leakage against the LNA input ratings before applying full RF power. Do not rely solely on diode clamps.
- **Noise blanking:** Measure the receiver noise floor with the RFPA connected and disconnected. Verify the J13 termination and RFPA tolerance of the resulting output impedance.
- **Timing:** Synchronize TXgate, RFPA enable and receiver acquisition with the MRI pulse sequence. Allow sufficient switching, coil ring-down and receiver recovery time.
- **Two-stage LNA:** Check cascaded gain, interstage matching, oscillation, overload recovery and Red Pitaya input headroom. Additional gain does not inherently improve the input-referred SNR.
- **PCB layout:** Use short RF paths, a continuous ground plane, suitable RF components, effective supply decoupling and separation between RF, digital control and sensitive LNA circuitry.

## Project status

Adapted design for RI-MRI. RF performance, isolation, noise blanking and switching timing require bench validation before full-power operation.

## Original design and acknowledgements

Based on the OCRA Tabletop MRI T/R switch design by **Marcus Prier**, Forschungscampus *STIMULATE*, Otto-von-Guericke University Magdeburg, Germany.

Original design documentation: [Transmit/Receive Switch for the OCRA Tabletop MRI System](https://zeugmatographix.org/ocra/2021/09/30/transmit-receive-switch-for-the-ocra-tabletop-mri-system/).

The RI-MRI version adapts the original circuit to its low-field operating frequency and system requirements.
