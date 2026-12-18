# Wireless Channel Fading & Diversity Simulator

An interactive MATLAB GUI application (`uifigure`) designed to simulate and visualize the performance of digital modulation schemes over wireless fading channels, comparing **Single-Input Single-Output (SISO)** reception against **Two-Branch Maximal Ratio Combining (MRC)** receive diversity.

---

## Key Features

* **Channel Models:**
  * **Rayleigh Fading:** Models non-line-of-sight (NLOS) multipath propagation using complex Gaussian channel coefficients.
  * **Rician Fading:** Models line-of-sight (LOS) propagation with a dominant specular component ($K = 3$).
  * **AWGN:** Additive White Gaussian Noise baseline channel without fading.
* **Digital Modulation Schemes:**
  * **BPSK** (Binary Phase Shift Keying — 1 bit/symbol)
  * **QPSK** (Quadrature Phase Shift Keying — 2 bits/symbol, unit average power normalized)
* **Spatial Diversity Comparison:**
  * Evaluates bit error rate (BER) performance of **SISO** (1 Tx, 1 Rx) versus **Two-Branch MRC** (1 Tx, 2 Rx) using coherent channel phase compensation and weighting ($h_1^* y_1 + h_2^* y_2$).
* **Dual Real-Time Plots:**
  * **BER vs. SNR Curve:** Semi-log plot comparing SISO and 2-branch MRC bit error rates across $0\text{ dB}$ to $20\text{ dB}$.
  * **Waveform Snapshot:** Time-domain comparison of the first 100 transmitted vs. received in-phase signal samples at the user-specified SNR.

---

## Prerequisites

* **MATLAB** (R2019b or later recommended for full `uifigure` and `uiaxes` support)
* No additional toolboxes are required (uses core MATLAB functions).

---

## Installation & Usage

1. Clone or download this repository, or copy the source code into a file named **`WirelessSimulator.m`**.
2. Open MATLAB and navigate to the folder containing `WirelessSimulator.m`.
3. Run the application from the MATLAB Command Window:
   ```matlab
   WirelessSimulator
   ```
4. Configure your simulation parameters in the **SIMULATION CONTROL** panel and click **Start Simulation**.

---

## Simulator Controls

| Control | Description | Default |
| :--- | :--- | :--- |
| **SNR (dB)** | Sets the target Signal-to-Noise Ratio for the time-domain waveform snapshot plot. | `2` |
| **Number of bits** | Total number of random bits generated per SNR point in the Monte Carlo simulation. | `1e+05` |
| **Channel Type** | Selects the wireless propagation model (`Rayleigh`, `Rician`, or `AWGN`). | `Rayleigh` |
| **Modulation** | Selects the digital modulation scheme (`BPSK` or `QPSK`). | `BPSK` |
| **Start Simulation** | Executes the Monte Carlo BER sweep ($0\text{–}20\text{ dB}$) and updates both plots. | — |
| **Reset Simulation** | Restores all input fields to default values and clears the plot axes. | — |

---

## Mathematical Model

For a transmitted complex baseband symbol $x$ over a flat-fading channel with noise $n_i \sim \mathcal{CN}(0, 2\sigma^2)$:

* **Received Signal on Branch $i$:**
  $$y_i = h_i x + n_i$$

* **SISO Equalized Decision Variable:**
  $$\hat{x}_{\text{SISO}} = h_1^* y_1 = |h_1|^2 x + h_1^* n_1$$

* **Two-Branch MRC Combined Decision Variable:**
  $$\hat{x}_{\text{MRC}} = h_1^* y_1 + h_2^* y_2 = \left(|h_1|^2 + |h_2|^2\right) x + h_1^* n_1 + h_2^* n_2$$

---

## Future Enhancements

* Add analytical/theoretical BER curves for validation against Monte Carlo results.
* Support higher-order QAM constellations (**16-QAM**, **64-QAM**).
* Include additional receive diversity techniques such as **Selection Combining (SC)** and **Equal Gain Combining (EGC)**.
