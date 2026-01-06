clc; clear; close all;

%% ========= Source bits: random OR text =========
useRandom = true;  % ভালো গ্রাফের জন্য true রাখা ভালো
if useRandom
    rng(42);            
    Nbits   = 100000; % QAM এর জন্য ১ লক্ষ বিট নিলাম (মসৃণ গ্রাফের জন্য)
    tx_bits = randi([0 1], 1, Nbits);
else
    txt1    = 'Information and communication engineering';
    symbols = double(txt1);                        
    bits8   = de2bi(symbols, 8, 'left-msb');       
    tx_bits = reshape(bits8, 1,[]);               
end

%% ========== Settings ==========
SNR           = 0:2:25;                      
M             = 16;           % 16-QAM
bps           = log2(M);
colors        = lines(3);     % 3 channels
channel_types = {'AWGN', 'Rayleigh', 'Rician'};  
K             = 10;           % Rician K-factor

%% ========= Padding bits ==========
remBits = mod(numel(tx_bits), bps);
if remBits == 0
    tx_bits_padded = tx_bits;
    validBits      = numel(tx_bits);
else
    pad            = zeros(1, bps - remBits);
    tx_bits_padded = [tx_bits, pad];
    validBits      = numel(tx_bits);        
end

%% ========= Bit to symbol conversion ==========
tx_bits_mat = reshape(tx_bits_padded, [], bps);
tx_syms_int = bi2de(tx_bits_mat, 'left-msb');          

%% ========= M-QAM Modulation (Gray coding) ==========
% pskmod এর বদলে qammod
% 'UnitAveragePower', true দিলে এটি PSK এর সাথে তুলনা করার জন্য সুবিধাজনক হয়
% কিন্তু পুরোনো ভার্সনের ম্যাটল্যাবে এটি সাপোর্ট নাও করতে পারে, তাই সাধারণভাবেই দিলাম।
% awgn(..., 'measured') অটোমেটিক পাওয়ার ঠিক করে নেবে।

mod_syms = qammod(tx_syms_int, M, 'gray');

%% ========= Loop over channels ==========
figure; hold on; grid on;
legtxt = cell(1, numel(channel_types));

for chIdx = 1:length(channel_types)
    chType = channel_types{chIdx};
    fprintf('=== Channel: %s ===\n', chType);
    BER = zeros(size(SNR));
    
    for i = 1:numel(SNR)
        EbNo = SNR(i);
        
        switch chType
            case 'AWGN'
                % QAM এ পাওয়ার ১ থাকে না, তাই 'measured' খুব গুরুত্বপূর্ণ
                rx_signal = awgn(mod_syms, EbNo, 'measured');
                
            case 'Rayleigh'
                h = (1/sqrt(2))*(randn(size(mod_syms)) + 1j*randn(size(mod_syms)));
                faded = h .* mod_syms;
                noisy = awgn(faded, EbNo, 'measured');
                
                % Equalization (Zero Forcing)
                % QAM এ এম্পলিচিউড জরুরি, তাই ভাগ করাটা খুব সেনসিটিভ
                rx_signal = noisy ./ h; 
                
            case 'Rician'
                s = sqrt(K / (K+1)); 
                sigma = sqrt(1 / (2*(K+1)));
                h = (s + sigma * randn(size(mod_syms))) + 1j * (sigma * randn(size(mod_syms)));
                faded = h .* mod_syms;
                noisy = awgn(faded, EbNo, 'measured');
                
                % Equalization
                rx_signal = noisy ./ h; 
                
            otherwise
                error('Unknown channel type');
        end
        
        % --- Demodulation (QAM) ---
        % pskdemod এর বদলে qamdemod
        rx_syms_int  = qamdemod(rx_signal, M, 'gray');
        
        % --- Bits Recovery ---
        rx_bits_mat  = de2bi(rx_syms_int, bps, 'left-msb');
        rx_bits_all  = reshape(rx_bits_mat, 1, []);
        rx_bits      = rx_bits_all(1:validBits);
        
        [~, ber] = biterr(tx_bits, rx_bits);
        BER(i)   = ber;
    end
    
    % --- Plot ---
    semilogy(SNR, BER, '-o', 'LineWidth', 1.5, 'Color', colors(chIdx,:));
    legtxt{chIdx} = chType;
end

xlabel('SNR (dB)');
ylabel('Bit Error Rate (BER)');
title(sprintf('BER vs SNR - %d-QAM over Different Channels', M));
legend(legtxt, 'Location', 'southwest');
set(gca, 'YScale', 'log');  
ylim([1e-5 1]);