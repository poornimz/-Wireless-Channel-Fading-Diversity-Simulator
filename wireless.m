%% Wireless Channel Fading & Diversity Simulator
% Modules: AWGN, Rayleigh, Rician | BPSK & QPSK | BER vs SNR | SISO vs 2-Branch MRC
clear; clc; close all;

%% 1. Simulation Parameters
N_bits = 2e5;                  % Number of bits (even number for QPSK)
EbN0_dB = 0:2:24;              % SNR per bit range in dB
EbN0_lin = 10.^(EbN0_dB / 10); % Linear Eb/N0
K_dB = 6;                      % Rician K-factor in dB (Ratio of LoS to scattered power)
K_lin = 10^(K_dB / 10);        % Linear Rician K-factor

% Pre-allocate BER storage arrays
ber_bpsk_awgn     = zeros(size(EbN0_dB));
ber_bpsk_rayleigh = zeros(size(EbN0_dB));
ber_bpsk_rician   = zeros(size(EbN0_dB));
ber_bpsk_mrc2     = zeros(size(EbN0_dB));

ber_qpsk_awgn     = zeros(size(EbN0_dB));
ber_qpsk_rayleigh = zeros(size(EbN0_dB));
ber_qpsk_mrc2     = zeros(size(EbN0_dB));

%% 2. Generate Random Binary Data
tx_bits = randi([0 1], 1, N_bits);

%% 3. Digital Modulation (Normalized to Unit Symbol Energy Es = 1)
% --- BPSK (1 bit per symbol) ---
s_bpsk = 2 * tx_bits - 1; 

% --- QPSK (2 bits per symbol, Gray-coded) ---
bits_reshaped = reshape(tx_bits, 2, []);
I_bits = 2 * bits_reshaped(1, :) - 1;
Q_bits = 2 * bits_reshaped(2, :) - 1;
s_qpsk = (I_bits + 1j * Q_bits) / sqrt(2);

%% 4. Main SNR Loop
for idx = 1:length(EbN0_dB)
    ebno = EbN0_lin(idx);
    
    % =====================================================================
    % PART A: BPSK SIMULATIONS (k = 1 bit/symbol -> Es/N0 = Eb/N0)
    % =====================================================================
    N0_bpsk = 1 / ebno;
    noise_sigma_bpsk = sqrt(N0_bpsk / 2);
    N_sym_bpsk = length(s_bpsk);
    
    % 1. BPSK over AWGN
    n1 = noise_sigma_bpsk * (randn(1, N_sym_bpsk) + 1j * randn(1, N_sym_bpsk));
    y_awgn = s_bpsk + n1;
    rx_bits_awgn = real(y_awgn) > 0;
    ber_bpsk_awgn(idx) = mean(rx_bits_awgn ~= tx_bits);
    
    % 2. BPSK over Rayleigh Fading (SISO)
    h1 = (randn(1, N_sym_bpsk) + 1j * randn(1, N_sym_bpsk)) / sqrt(2);
    y_ray = h1 .* s_bpsk + n1;
    y_ray_eq = y_ray ./ h1; % Zero-Forcing Equalization
    rx_bits_ray = real(y_ray_eq) > 0;
    ber_bpsk_rayleigh(idx) = mean(rx_bits_ray ~= tx_bits);
    
    % 3. BPSK over Rician Fading (SISO, K = 6 dB)
    los_comp = sqrt(K_lin / (K_lin + 1));
    nlos_comp = sqrt(1 / (K_lin + 1)) * h1;
    h_rician = los_comp + nlos_comp;
    y_ric = h_rician .* s_bpsk + n1;
    y_ric_eq = y_ric ./ h_rician;
    rx_bits_ric = real(y_ric_eq) > 0;
    ber_bpsk_rician(idx) = mean(rx_bits_ric ~= tx_bits);
    
    % 4. BPSK over Rayleigh Fading with 2-Branch MRC (1x2 SIMO)
    h2 = (randn(1, N_sym_bpsk) + 1j * randn(1, N_sym_bpsk)) / sqrt(2);
    n2 = noise_sigma_bpsk * (randn(1, N_sym_bpsk) + 1j * randn(1, N_sym_bpsk));
    
    y1 = h1 .* s_bpsk + n1; % Branch 1 received signal
    y2 = h2 .* s_bpsk + n2; % Branch 2 received signal
    
    % MRC Combining Formula
    y_mrc = (conj(h1) .* y1 + conj(h2) .* y2) ./ (abs(h1).^2 + abs(h2).^2);
    rx_bits_mrc = real(y_mrc) > 0;
    ber_bpsk_mrc2(idx) = mean(rx_bits_mrc ~= tx_bits);
    
    % =====================================================================
    % PART B: QPSK SIMULATIONS (k = 2 bits/symbol -> Es/N0 = 2 * Eb/N0)
    % =====================================================================
    N0_qpsk = 1 / (2 * ebno);
    noise_sigma_qpsk = sqrt(N0_qpsk / 2);
    N_sym_qpsk = length(s_qpsk);
    
    nq1 = noise_sigma_qpsk * (randn(1, N_sym_qpsk) + 1j * randn(1, N_sym_qpsk));
    hq1 = (randn(1, N_sym_qpsk) + 1j * randn(1, N_sym_qpsk)) / sqrt(2);
    
    % 1. QPSK over AWGN
    yq_awgn = s_qpsk + nq1;
    rx_q_awgn = reshape([real(yq_awgn) > 0; imag(yq_awgn) > 0], 1, []);
    ber_qpsk_awgn(idx) = mean(rx_q_awgn ~= tx_bits);
    
    % 2. QPSK over Rayleigh Fading (SISO)
    yq_ray = hq1 .* s_qpsk + nq1;
    yq_ray_eq = yq_ray ./ hq1;
    rx_q_ray = reshape([real(yq_ray_eq) > 0; imag(yq_ray_eq) > 0], 1, []);
    ber_qpsk_rayleigh(idx) = mean(rx_q_ray ~= tx_bits);
    
    % 3. QPSK over Rayleigh Fading with 2-Branch MRC (1x2 SIMO)
    hq2 = (randn(1, N_sym_qpsk) + 1j * randn(1, N_sym_qpsk)) / sqrt(2);
    nq2 = noise_sigma_qpsk * (randn(1, N_sym_qpsk) + 1j * randn(1, N_sym_qpsk));
    
    yq1 = hq1 .* s_qpsk + nq1;
    yq2 = hq2 .* s_qpsk + nq2;
    
    yq_mrc = (conj(hq1) .* yq1 + conj(hq2) .* yq2) ./ (abs(hq1).^2 + abs(hq2).^2);
    rx_q_mrc = reshape([real(yq_mrc) > 0; imag(yq_mrc) > 0], 1, []);
    ber_qpsk_mrc2(idx) = mean(rx_q_mrc ~= tx_bits);
end

%% 5. Theoretical BER Curves for Verification
ber_theo_awgn = 0.5 * erfc(sqrt(EbN0_lin));
ber_theo_rayleigh = 0.5 * (1 - sqrt(EbN0_lin ./ (1 + EbN0_lin)));

%% 6. Plotting Results
% Figure 1: Channel Comparison & Diversity Gain (BPSK)
figure('Name', 'BPSK Channel & Diversity Analysis', 'Color', 'w');
semilogy(EbN0_dB, ber_theo_awgn, 'k--', 'LineWidth', 1.5); hold on;
semilogy(EbN0_dB, ber_bpsk_awgn, 'bo', 'MarkerSize', 6, 'LineWidth', 1.2);
semilogy(EbN0_dB, ber_bpsk_rician, 'g-s', 'MarkerSize', 6, 'LineWidth', 1.5);
semilogy(EbN0_dB, ber_bpsk_mrc2, 'm-^', 'MarkerSize', 6, 'LineWidth', 1.5);
semilogy(EbN0_dB, ber_theo_rayleigh, 'r--', 'LineWidth', 1.5);
semilogy(EbN0_dB, ber_bpsk_rayleigh, 'rd', 'MarkerSize', 6, 'LineWidth', 1.2);
grid on; ylim([1e-5 1]);
xlabel('E_b/N_0 (dB)', 'FontWeight', 'bold');
ylabel('Bit Error Rate (BER)', 'FontWeight', 'bold');
title('BPSK BER Performance: AWGN vs. Rician vs. Rayleigh (SISO & 2-MRC)');
legend('AWGN (Theory)', 'AWGN (Sim)', ['Rician K=' num2str(K_dB) 'dB (Sim)'], ...
       'Rayleigh 2-Branch MRC', 'Rayleigh SISO (Theory)', 'Rayleigh SISO (Sim)', ...
       'Location', 'southwest');

% Figure 2: Modulation & Diversity Comparison (BPSK vs QPSK)
figure('Name', 'BPSK vs QPSK & Diversity', 'Color', 'w');
semilogy(EbN0_dB, ber_bpsk_rayleigh, 'r-o', 'LineWidth', 1.5); hold on;
semilogy(EbN0_dB, ber_qpsk_rayleigh, 'b--s', 'LineWidth', 1.5);
semilogy(EbN0_dB, ber_bpsk_mrc2, 'm-^', 'LineWidth', 1.5);
semilogy(EbN0_dB, ber_qpsk_mrc2, 'c--d', 'LineWidth', 1.5);
grid on; ylim([1e-5 1]);
xlabel('E_b/N_0 (dB)', 'FontWeight', 'bold');
ylabel('Bit Error Rate (BER)', 'FontWeight', 'bold');
title('BPSK vs. QPSK: SISO vs. Two-Branch MRC over Rayleigh Fading');
legend('BPSK SISO (Rayleigh)', 'QPSK SISO (Rayleigh)', ...
       'BPSK 2-Branch MRC', 'QPSK 2-Branch MRC', 'Location', 'southwest');
