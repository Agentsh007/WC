clc; clear; close all;

%% Basic Settings
% CHANGE: N must be a multiple of 3 for the Rate 3/4 puncture pattern to work.
% We use 99996 because it is divisible by both 2 (for Rate 2/3) and 3 (for Rate 3/4).
N = 99996; 

mod_types = [4 8 16 32];
EbN0dB = 0:10;
order = {'4-psk', '8-psk', '16-psk', '32-psk'};
channel_types ={'awgn', 'rayleigh', 'rician'};
color_types = {'b-o', 'r-s', 'g-^', 'k-d'};
rate_types = {2/3, 3/4};

%% Encoding Setup 
trellis = poly2trellis(7, [171 133]);
tblen = 34;

BER = zeros(length(rate_types), length(EbN0dB)); % Fixed pre-allocation size

%% Modulation
figure
grid on;
hold on;
title('SNR vs BER');
xlabel('SNR'); ylabel('BER');
set(gca, 'YScale', 'log')

for r = 1:length(rate_types)
    % Define rates and patterns
    if r == 1
        R = 2/3;
        puncture_pattern = [1 1 1 0];
    elseif r == 2 
        R = 3/4;
        puncture_pattern = [1 1 0 1 1 0];
    end
    
    M = 8; % Fixed to 8-PSK as per your code logic
    k_bits = log2(M);
    
    data = randi([0 1], N, 1);
    
    % 1. Convolutional Encoding
    ccEncoded = convenc(data, trellis);
    
    % 2. Puncturing
    % Create a repeating vector of the puncture pattern to match ccEncoded length
    puncVector = repmat(puncture_pattern, 1, ceil(length(ccEncoded)/length(puncture_pattern)));
    puncVector = puncVector(1:length(ccEncoded)); % Trim to exact length
    ccEncodedP = ccEncoded(puncVector == 1);
    
    encLen = length(ccEncodedP);
    
    % 3. Padding for Modulation (must be multiple of k_bits)
    pad = mod(-encLen, k_bits);
    if pad > 0
        ccEncodedP = [ccEncodedP; zeros(pad, 1)];
    end
    
    reshaped = reshape(ccEncodedP, k_bits, []);
    txSym = pskmod(bi2de(reshaped.', 'left-msb'), M);
    
    for n = 1:length(EbN0dB)
        SNR = EbN0dB(n) + 10 * log10(k_bits * R);
        
        % Channel (AWGN only for this snippet)
        rxSym = awgn(txSym, SNR, 'measured');
        
        % Demodulation
        rxBitsMatrix = de2bi(pskdemod(rxSym, M), k_bits, 'left-msb').';
        rxBits = rxBitsMatrix(:);
        
        % 4. Remove Modulation Padding
        % We only keep the bits that were actually part of the encoded message
        rxBits = rxBits(1:encLen);
        
        % 5. Viterbi Decoding
        % Because N is now aligned, rxBits length matches the puncture requirement
        rxDec = vitdec(rxBits, trellis, tblen, 'trunc', 'hard', puncture_pattern);
        
        [noe, ber] = biterr(data, rxDec);
        BER(r, n) = ber;
    end
    
    semilogy(EbN0dB, BER(r, :), color_types{r}, 'LineWidth', 1.5);
end

legend({'Rate 2/3', 'Rate 3/4'}, 'Location', 'southeast'); % Updated legend