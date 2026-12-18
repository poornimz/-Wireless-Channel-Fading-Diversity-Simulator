function WirelessSimulator()
    % Create main UI Figure
    fig = uifigure('Name', 'MATLAB App', 'Position', [100 100 950 620], ...
                   'Color', [0.35 0.37 0.39]);

    % Title Label
    uilabel(fig, 'Text', 'WIRELESS CHANNEL FADING & DIVERSITY SIMULATOR', ...
            'Position', [150 570 650 30], 'FontSize', 16, 'FontWeight', 'bold', ...
            'FontColor', 'white', 'HorizontalAlignment', 'center');

    % Simulation Control Panel
    ctrlPanel = uipanel(fig, 'Title', 'SIMULATION CONTROL', ...
                        'Position', [185 430 580 130], 'FontWeight', 'bold', ...
                        'BackgroundColor', [0.92 0.92 0.92]);

    % SNR Input
    uilabel(ctrlPanel, 'Text', 'SNR(dB)', 'Position', [20 75 60 22]);
    uilabel(ctrlPanel, 'Text', '10', 'Position', [120 75 30 22]);
    snrField = uieditfield(ctrlPanel, 'numeric', 'Value', 2, ...
                           'Position', [150 75 90 22]);

    % Number of Bits Input
    uilabel(ctrlPanel, 'Text', 'Number of bits', 'Position', [20 30 90 22]);
    uilabel(ctrlPanel, 'Text', '10', 'Position', [120 30 30 22]);
    bitsField = uieditfield(ctrlPanel, 'numeric', 'Value', 1e5, ...
                            'ValueDisplayFormat', '%.0e', ...
                            'Position', [150 30 90 22]);

    % Reset Button
    resetBtn = uibutton(ctrlPanel, 'Text', 'Reset Simulation', ...
                        'Position', [420 72 120 26], ...
                        'BackgroundColor', [0.85 0.33 0.31], 'FontColor', 'white');

    % Start Button
    startBtn = uibutton(fig, 'Text', 'Start Simulation', ...
                        'Position', [185 390 110 26], ...
                        'BackgroundColor', [0.22 0.72 0.29], 'FontColor', 'black');

    % Channel Type Dropdown
    uilabel(fig, 'Text', 'Channel Type', 'Position', [360 355 85 22], ...
            'FontColor', [0.2 0.8 0.9], 'FontWeight', 'bold');
    channelDrop = uidropdown(fig, 'Items', {'Rayleigh', 'Rician', 'AWGN'}, ...
                             'Value', 'Rayleigh', 'Position', [450 355 110 22], ...
                             'BackgroundColor', [0.2 0.75 0.85], 'FontColor', 'white');

    % Modulation Dropdown
    uilabel(fig, 'Text', 'Modulation', 'Position', [372 315 75 22], ...
            'FontColor', [0.2 0.8 0.9], 'FontWeight', 'bold');
    modDrop = uidropdown(fig, 'Items', {'BPSK', 'QPSK'}, ...
                         'Value', 'BPSK', 'Position', [450 315 110 22], ...
                         'BackgroundColor', [0.2 0.75 0.85], 'FontColor', 'white');

    % Left Plot: BER vs SNR
    axBER = uiaxes(fig, 'Position', [120 40 330 250], ...
                   'BackgroundColor', 'white', 'XColor', 'white', 'YColor', 'white');
    axBER.Title.Color = 'white';
    axBER.XLabel.String = 'SNR (dB)';
    axBER.YLabel.String = 'Bit Error Rate';
    axBER.YScale = 'log';
    ylim(axBER, [1e-6 1]);
    xlim(axBER, [0 20]);
    grid(axBER, 'on');

    % Right Plot: Transmitted vs Received Signal
    axSig = uiaxes(fig, 'Position', [480 40 330 250], ...
                   'BackgroundColor', 'white', 'XColor', 'white', 'YColor', 'white');
    axSig.Title.Color = 'white';
    axSig.XLabel.String = 'Sample';
    axSig.YLabel.String = 'In-phase Amplitude';
    ylim(axSig, [-2 3]);
    xlim(axSig, [0 100]);
    grid(axSig, 'on');

    % Assign Button Callbacks
    startBtn.ButtonPushedFcn = @(~,~) runSimulation();
    resetBtn.ButtonPushedFcn = @(~,~) resetSimulation();

    % Run once on startup to display initial results
    runSimulation();

    function runSimulation()
        N = round(bitsField.Value);
        targetSNR = snrField.Value;
        chType = channelDrop.Value;
        modType = modDrop.Value;
        snrRange = 0:2:20;

        berSISO = zeros(size(snrRange));
        berMRC  = zeros(size(snrRange));

        % Generate random bits and modulate
        if strcmp(modType, 'BPSK')
            bits = randi([0 1], N, 1);
            tx = 2*bits - 1; % -1 and +1
            bitsPerSym = 1;
        else % QPSK
            bits = randi([0 1], N, 2);
            tx = ((2*bits(:,1)-1) + 1j*(2*bits(:,2)-1)) / sqrt(2);
            bitsPerSym = 2;
        end

        numSyms = size(tx, 1);

        % Simulate across SNR range (0 to 20 dB)
        for idx = 1:length(snrRange)
            ebno = 10^(snrRange(idx)/10);
            snrLin = ebno * bitsPerSym;
            noiseVar = 1 / (2 * snrLin);

            % Channel generation
            if strcmp(chType, 'Rayleigh')
                h1 = (randn(numSyms,1) + 1j*randn(numSyms,1)) / sqrt(2);
                h2 = (randn(numSyms,1) + 1j*randn(numSyms,1)) / sqrt(2);
            elseif strcmp(chType, 'Rician')
                K = 3; % Rician K-factor
                h1 = sqrt(K/(K+1)) + sqrt(1/(K+1))*(randn(numSyms,1) + 1j*randn(numSyms,1))/sqrt(2);
                h2 = sqrt(K/(K+1)) + sqrt(1/(K+1))*(randn(numSyms,1) + 1j*randn(numSyms,1))/sqrt(2);
            else % AWGN
                h1 = ones(numSyms,1);
                h2 = ones(numSyms,1);
            end

            n1 = sqrt(noiseVar) * (randn(numSyms,1) + 1j*randn(numSyms,1));
            n2 = sqrt(noiseVar) * (randn(numSyms,1) + 1j*randn(numSyms,1));

            % SISO Reception & Equalization
            y1 = h1 .* tx + n1;
            eqSISO = conj(h1) .* y1;

            % 2-Branch MRC Reception
            y2 = h2 .* tx + n2;
            eqMRC = conj(h1) .* y1 + conj(h2) .* y2;

            % Demodulate & Compute BER
            if strcmp(modType, 'BPSK')
                rxBitsSISO = real(eqSISO) > 0;
                rxBitsMRC  = real(eqMRC) > 0;
                berSISO(idx) = mean(rxBitsSISO ~= bits);
                berMRC(idx)  = mean(rxBitsMRC ~= bits);
            else
                rxSISO = [real(eqSISO) > 0, imag(eqSISO) > 0];
                rxMRC  = [real(eqMRC) > 0,  imag(eqMRC) > 0];
                berSISO(idx) = mean(rxSISO(:) ~= bits(:));
                berMRC(idx)  = mean(rxMRC(:) ~= bits(:));
            end
        end

        % Plot 1: BER vs SNR
        cla(axBER);
        semilogy(axBER, snrRange, max(berSISO, 1e-6), '-o', 'Color', [0 0.2 0.7], ...
                 'LineWidth', 1.2, 'MarkerSize', 5);
        hold(axBER, 'on');
        semilogy(axBER, snrRange, max(berMRC, 1e-6), '-s', 'Color', [0.8 0.1 0.1], ...
                 'LineWidth', 1.2, 'MarkerSize', 5);
        hold(axBER, 'off');
        axBER.Title.String = sprintf('%s - %s BER vs SNR', chType, modType);
        legend(axBER, {'SISO', 'Two-branch MRC'}, 'Location', 'southwest');
        ylim(axBER, [1e-6 1]);

        % Simulate waveform snapshot at user-selected SNR (first 100 samples)
        ebnoSnap = 10^(targetSNR/10);
        nVarSnap = 1 / (2 * ebnoSnap * bitsPerSym);
        if strcmp(chType, 'Rayleigh')
            hSnap = (randn(100,1) + 1j*randn(100,1)) / sqrt(2);
        elseif strcmp(chType, 'Rician')
            K = 3;
            hSnap = sqrt(K/(K+1)) + sqrt(1/(K+1))*(randn(100,1) + 1j*randn(100,1))/sqrt(2);
        else
            hSnap = ones(100,1);
        end
        nSnap = sqrt(nVarSnap) * (randn(100,1) + 1j*randn(100,1));
        rxSnap = hSnap .* tx(1:100) + nSnap;

        % Plot 2: Transmitted vs Received Signal
        cla(axSig);
        plot(axSig, 1:100, real(tx(1:100)), 'Color', [0 0.2 0.7], 'LineWidth', 1);
        hold(axSig, 'on');
        plot(axSig, 1:100, real(rxSnap), 'Color', [0.85 0.1 0.1], 'LineWidth', 1);
        hold(axSig, 'off');
        axSig.Title.String = 'Transmitted vs Received Signal';
        legend(axSig, {'Transmitted', 'Received'}, 'Location', 'northeast');
        ylim(axSig, [-2 3]);
    end

    function resetSimulation()
        snrField.Value = 2;
        bitsField.Value = 1e5;
        channelDrop.Value = 'Rayleigh';
        modDrop.Value = 'BPSK';
        cla(axBER);
        cla(axSig);
    end
end
