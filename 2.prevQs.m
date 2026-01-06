clc; clear; close all;

%% ========= 1. Input Data Setup =========
% প্রশ্নে দেওয়া বাইনারি সিকোয়েন্স
tx_bits = [1 0 0 1 1 0 1 0 1 1]; 
N = length(tx_bits); % মোট বিট সংখ্যা

%% ========= 2. Settings =========
Tb = 1;             % Bit duration (প্রতিটি বিটের সময় ১ সেকেন্ড)
fc = 2;             % Carrier Frequency (2 Hz ধরলাম যাতে ওয়েভ বোঝা যায়)
Fs = 100;           % Sampling Frequency (গ্রাফ স্মুথ করার জন্য)
t_bit = 0:1/Fs:Tb-(1/Fs); % একটি বিটের সময়ের ভেক্টর

% Amplitude setting for Free Space Propagation
A = 1;              % Transmitted Amplitude

%% ========= 3. BPSK Modulation (Transmitter) =========
% BPSK Logic: 
% Bit 1 -> +A*cos(2*pi*fc*t)
% Bit 0 -> -A*cos(2*pi*fc*t) (180 degree phase shift)

tx_signal = [];     % পুরো সিগন্যাল রাখার জন্য খালি ভেক্টর
carrier   = A * cos(2*pi*fc*t_bit); % ক্যারিয়ার সিগন্যাল

for i = 1:N
    if tx_bits(i) == 1
        % ১ হলে পজিটিভ ফেজ
        tx_signal = [tx_signal carrier];
    else
        % ০ হলে নেগেটিভ ফেজ (১৮০ ডিগ্রি শিফট)
        tx_signal = [tx_signal -carrier];
    end
end

% পুরো সময়ের ভেক্টর তৈরি (প্লট করার জন্য)
t_total = 0:1/Fs:(N*Tb)-(1/Fs);

%% ========= 4. Channel (Free Space + AWGN) =========
% প্রশ্নে বলা হয়েছে "Free space propagation" এবং "Add White Gaussian Noise"
SNR_dB = 10; % নয়েজ লেভেল (দৃশ্যমান করার জন্য ১০ ডিবি নেওয়া হলো)

% সিগন্যাল পাওয়ার এবং নয়েজ ক্যালকুলেশন
sig_power = mean(tx_signal.^2);
noise_power = sig_power / (10^(SNR_dB/10));
noise = sqrt(noise_power) * randn(size(tx_signal));

% রিসিভ করা সিগন্যাল
rx_signal = tx_signal + noise;

%% ========= 5. Coherent Correlation Demodulation (Receiver) =========
% রিসিভার লজিক: 
% ১. রিসিভ সিগন্যালকে লোকাল ক্যারিয়ার দিয়ে গুণ করা।
% ২. প্রতিটি বিট পিরিয়ডে ইন্টিগ্রেশন (Integrate) করা।
% ৩. থ্রেশহোল্ড চেক করা (০ এর বড় হলে ১, ছোট হলে ০)।

detected_bits = zeros(1, N);
integrator_output = zeros(1, N);

samples_per_bit = length(t_bit);

for i = 1:N
    % ১. বর্তমান বিটের অংশটুকু কেটে নেওয়া
    start_idx = (i-1)*samples_per_bit + 1;
    end_idx   = i*samples_per_bit;
    
    segment = rx_signal(start_idx:end_idx);
    
    % ২. কোহেরেন্ট ডিটেকশন (গুণ + ইন্টিগ্রেশন)
    product = segment .* carrier; 
    integration_val = trapz(t_bit, product); % Integration
    integrator_output(i) = integration_val;  % প্লটের জন্য মান রাখা হলো
    
    % ৩. ডিসিশন নেওয়া
    if integration_val > 0
        detected_bits(i) = 1;
    else
        detected_bits(i) = 0;
    end
end

%% ========= 6. Plotting (As per Question a, b, c) =========
figure('Position', [100, 100, 1000, 800]);

% --- (a) BPSK modulated signal with and without noise ---
subplot(4,1,1);
plot(t_total, tx_signal, 'LineWidth', 1.5);
title('(a) Transmitted BPSK Signal (Without Noise)');
ylabel('Amplitude'); grid on;
ylim([-2 2]);

subplot(4,1,2);
plot(t_total, rx_signal, 'r');
title('(a) Received BPSK Signal (With White Gaussian Noise)');
ylabel('Amplitude'); grid on;

% --- (b) Output of the coherent correlation receiver ---
subplot(4,1,3);
stem(1:N, integrator_output, 'filled', 'LineWidth', 1.5);
hold on;
yline(0, 'k--', 'Threshold'); % থ্রেশহোল্ড লাইন
title('(b) Output of Coherent Correlation Receiver (Integrator Output)');
ylabel('Correlator Value'); grid on;
xticks(1:N);

% --- (c) Transmitted and Detected binary sequence ---
subplot(4,1,4);
% একটু ফাঁকা করে দেখানোর জন্য শিফট করা হলো
stem(1:N, tx_bits, 'bo', 'LineWidth', 1.5, 'MarkerSize', 8); hold on;
stem(1:N, detected_bits, 'r*', 'LineWidth', 1.5, 'MarkerSize', 8);
title('(c) Transmitted (Blue Circle) vs Detected (Red Star) Binary Sequence');
xlabel('Bit Index'); ylabel('Binary Value');
legend('Transmitted', 'Detected');
ylim([-0.5 1.5]); grid on;
xticks(1:N);