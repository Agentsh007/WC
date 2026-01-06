clc; clear; close all;

% --- Parameters ---
N = 50000;
EbN0dB = 0:8;
M = 4; k = log2(M); % Fixed QPSK

% --- Define Rates ---
% Rate 1/2: 2 generators | Rate 1/3: 3 generators
rates = [1/2, 1/3];
gens  = {[171 133], [171 133 165]}; 
labels = {'Rate 1/2', 'Rate 1/3'};

ber_coded = zeros(2, length(EbN0dB));

for i = 1:length(rates)
    R = rates(i);
    trellis = poly2trellis(7, gens{i}); % Generate trellis for specific rate
    tblen = 32;

    data = randi([0 1], N, 1);
    
    % Encode
    ccEncoded = convenc(data, trellis);
    
    % Padding
    encLen = length(ccEncoded);
    pad = mod(-encLen, k);
    if pad>0; ccEncoded=[ccEncoded; zeros(pad,1)]; end
    
    % Modulate
    txSym = pskmod(bi2de(reshape(ccEncoded, k, []).','left-msb'), M);
    
    for n = 1:length(EbN0dB)
        % SNR adjusts with Rate R
        SNR = EbN0dB(n) + 10*log10(k*R);
        
        rxSym = awgn(txSym, SNR, 'measured');
        
        rxDec = pskdemod(rxSym, M);
        rxBits = de2bi(rxDec, k, 'left-msb').'; rxBits = rxBits(:);
        rxBits = rxBits(1:encLen); % Remove pad
        
        rxDecoded = vitdec(rxBits, trellis, tblen, 'trunc', 'hard');
        ber_coded(i,n) = mean(data ~= rxDecoded(1:N));
    end
end

% --- Plot ---
figure; semilogy(EbN0dB, ber_coded(1,:), '-ob'); hold on;
semilogy(EbN0dB, ber_coded(2,:), '-or'); grid on;
legend(labels); title('Q1: Rate 1/2 vs Rate 1/3 (QPSK, AWGN)');
xlabel('Eb/No (dB)'); ylabel('BER');