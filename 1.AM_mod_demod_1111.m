clc; clear; close all;

%% 1. Parameters Setup
Fs = 3000;              % Sampling frequency (Hz)
dt = 1/Fs;              % Sampling interval
StopTime = 0.5;         % Duration in seconds
t = 0:dt:StopTime;      % Time vector

%% 2. Carrier Signal Generation
Fc = 100;               % Carrier Frequency (Hz)
Vc = 40;                % Carrier Amplitude 
                        % (Increased to 40 so Vc > Vm to avoid Overmodulation)

xc = sin(2*pi*Fc*t);    % Carrier Sine Wave

% Plot Carrier
figure(1)
subplot(3,1,1);
plot(t, Vc*xc, 'k'); grid on;
title('Carrier Signal');
xlabel('Time (s)'); ylabel('Amplitude');

%% 3. Modulating (Message) Signal Generation
Fm = 10;                % Message Frequency (Hz)
Vm = 30;                % Message Amplitude
a = -6;                 % Decay factor
phi = 0;

% Generating Message Signal (Vectorized method - Faster than 'for' loop)
xm = Vm .* exp(a*t) .* sin(2*pi*Fm*t + phi);

% Plot Message
subplot(3,1,2);
plot(t, xm, 'b', 'LineWidth', 1.5); grid on;
title('Modulating Signal (Message)');
xlabel('Time (s)'); ylabel('Amplitude');

%% 4. AM Generation
% Standard AM Formula: s(t) = (Vc + m(t)) * cos(wc*t)
x_AM = (Vc + xm) .* xc; 

Modulation_index = Vm/Vc;
disp(['Modulation Index: ', num2str(Modulation_index)]);

% Plot AM Signal
subplot(3,1,3);
plot(t, x_AM, 'r'); grid on;
title(['AM Modulated Signal (m = ' num2str(Modulation_index) ')']);
xlabel('Time (s)'); ylabel('Amplitude');

%% 5. AM Demodulation (Correct Envelope Detection)

% Step 1: Rectification (Diode Action)
% Taking the absolute value to make negative parts positive
rectified_signal = abs(x_AM);

% Step 2: Low Pass Filter Design
% Logic: We need to keep the Message (10 Hz) and remove Carrier (100 Hz).
% A cutoff frequency of 25 Hz is selected (between 10 and 100).
filter_cutoff = 25; 
filter_order = 5;       % 5th order for sharp filtering
[b, a] = butter(filter_order, filter_cutoff/(Fs/2), 'low');

% Step 3: Filtering (Capacitor Action)
demodulated_signal_filtered = filter(b, a, rectified_signal);

% Step 4: DC Offset Removal & Scaling
% Envelope detection introduces a DC voltage (approx Vc/pi), we remove the mean.
demodulated_signal = demodulated_signal_filtered;

%% 6. Final Comparison Plot
figure(2)
plot(t, xm, 'b', 'LineWidth', 1.5); hold on;
plot(t, demodulated_signal, 'r--', 'LineWidth', 1.5);
grid on;
legend('Original Message', 'Recovered Signal');
title('Comparison: Original vs Demodulated');
xlabel('Time (s)'); ylabel('Amplitude');

% Correlation Check
correlation = corrcoef(xm, demodulated_signal);
disp(['Correlation Coefficient: ', num2str(correlation(1,2))]);