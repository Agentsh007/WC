clc;   close all;   clear;

% Signal Generation and AM Modulation
% System parameters
fs = 44100;   % Sampling frequency (Hz)
t = 0:1/fs:2; % Time vector for 2 seconds
fc = 100000;  % Carrier frequency (Hz)

% A simple voice-like signal (low-frequency content)
f1 = 200;  f2 = 500;  f3 = 3000;
message_signal = 0.5*sin(2*pi*f1*t) + 0.3*sin(2*pi*f2*t) + 0.2*sin(2*pi*f3*t);
message_signal = message_signal / max(abs(message_signal));    % Normalize
Vm = max(message_signal)
% AM Modulation
% The modulated signal is: s(t) = Vc*(1 + Modulation_index * m(t))  * cos(2*pi*fc*t)
% Here we assume carrier amplitude 
Vc = 1
mod_ind = Vm/Vc     % Modulation index
carrier_signal = Vc*cos(2*pi*fc*t);
modulated_signal = Vc*(1 + mod_ind * message_signal) .* carrier_signal;

% Plot signals for visualization
figure;
subplot(3,1,1);
plot(t, message_signal);
title('Original Message Signal');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0.5 0.51]);   grid on;

subplot(3,1,2);
plot(t, modulated_signal);
title('AM Modulated Signal');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0.5 0.51]);   grid on;

% Envelope Demodulation with Butterworth Filter
% Filter specifications for the Butterworth bandpass filter
f_low_pass = 50;    % Low-pass cut-off frequency
f_high_pass = 8000; % High-pass cut-off frequency
filter_order = 4;   % Filter order, a common choice

% Design the Butterworth bandpass filter
% Wn is the normalized cutoff frequency, Wn = f_cutoff / (fs/2)
Wn_bandpass = [f_low_pass, f_high_pass] / (fs/2);
[b, a] = butter(filter_order, Wn_bandpass, 'bandpass');

% Envelope demodulation steps:
% 1. Rectify the modulated signal (full-wave)
rectified_signal = abs(modulated_signal);

% Pass the rectified signal through the Butterworth bandpass filter
demodulated_signal_filtered = filter(b, a, rectified_signal);

demodulated_signal = demodulated_signal_filtered;

% Extract the message signal by removing the DC offset
% The DC offset is approximately the carrier amplitude
%demodulated_signal = demodulated_signal_filtered - 1; 

Normalize the demodulated signal for comparison
demodulated_signal = demodulated_signal / max(abs(demodulated_signal));

% Plot the demodulated signal
subplot(3,1,3);
plot(t, demodulated_signal);
title('Demodulated Signal (after filtering)');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0.5 0.51]);   grid on;

% Calculate and display the correlation coefficient to check fidelity
correlation = corrcoef(message_signal, demodulated_signal);
disp(['Correlation between original and demodulated signal: ', num2str(correlation(1,2))]);




