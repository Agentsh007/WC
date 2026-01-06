% Step 1: Initialization
clc;
clear all;
close all;

% Step 2: Define Parameters and Input Sequence
M = 2;                  % Modulation Order for BPSK (M=2)
inputBits = [1 0 0 1 1 0 1 0 1 1]; % The sequence from Q1
SNR = 10;               % Assume a fixed SNR (e.g., 10 dB) for visualization

% Step 3: BPSK Modulation
% In BPSK, 0 maps to 1, and 1 maps to -1 (phases 0 and pi)
modulatedSignal = pskmod(inputBits, M);

% Step 4: Add AWGN Noise (Free space prop. + White Gaussian Noise)
% This satisfies Part (a) "with and without noise"
noisySignal = awgn(modulatedSignal, SNR, 'measured');

% Step 5: Coherent Correlation Demodulation
% 'pskdemod' mathematically performs the coherent detection and decision
demodulatedBits = pskdemod(noisySignal, M);

% Step 6: Plotting the Results
figure;

% --- Plot (a): BPSK Modulated Signal (With and Without Noise) ---
subplot(3,1,1);
% We plot the REAL part because BPSK information is on the real axis
plot(real(modulatedSignal), 'LineWidth', 2, 'DisplayName', 'Clean Signal');
hold on;
plot(real(noisySignal), 'r--', 'Marker', 'x', 'DisplayName', 'Noisy Signal');
title('(a) BPSK Signal: Clean (Blue) vs Noisy (Red)');
legend; grid on;
ylabel('Amplitude');

% --- Plot (b): Output of Coherent Correlation Receiver ---
% The "Output" of the correlator before the final decision (0 or 1) 
% is essentially the noisy signal values on the real axis.
subplot(3,1,2);
plot(real(noisySignal), 'mo-', 'LineWidth', 1.5);
title('(b) Output of Coherent Correlation Receiver (Soft Decision)');
xlabel('Symbol Index'); ylabel('Correlator Output');
grid on;

% --- Plot (c): Transmitted vs Detected Binary Sequence ---
subplot(3,1,3);
% Shift detected bits slightly up to make them visible against transmitted bits
stem(inputBits, 'b', 'LineWidth', 2, 'DisplayName', 'Tx Bits');
hold on;
stem(demodulatedBits, 'r--', 'LineWidth', 1.5, 'DisplayName', 'Rx Bits');
title('(c) Transmitted vs. Detected Binary Sequence');
legend; ylim([-0.5 1.5]); grid on;
xlabel('Bit Index'); ylabel('Bit Value');

% Check for errors
[numErrors, ber] = biterr(inputBits, demodulatedBits);
disp(['Total Errors: ', num2str(numErrors)]);