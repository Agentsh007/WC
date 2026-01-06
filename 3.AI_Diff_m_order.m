clc; clear; close all;

% --- Parameters ---
N = 50000; EbN0dB = 0:10;
M_values = [2, 4, 8, 16]; % Variable Modulation
trellis = poly2trellis(7, [171 133]); % Fixed Rate 1/2

ber_coded = zeros(length(M_values), length(EbN0dB));

for m = 1:length(M_values)
    M = M_values(m);
    k = log2(M);
    
    data = randi([0 1], N, 1);
    ccEncoded = convenc(data, trellis);
    
    encLen = length(ccEncoded);
    pad = mod(-encLen, k);
    if pad>0; ccEncoded=[ccEncoded; zeros(pad,1)]; end
    
    txSym = pskmod(bi2de(reshape(ccEncoded, k, []).','left-msb'), M);
    
    for n = 1:length(EbN0dB)
        % SNR depends on k (bits per symbol)
        SNR = EbN0dB(n) + 10*log10(k*0.5); 
        
        rxSym = awgn(txSym, SNR, 'measured');
        
        rxDec = pskdemod(rxSym, M);
        rxBits = de2bi(rxDec, k, 'left-msb').'; rxBits = rxBits(:);
        rxBits = rxBits(1:encLen);
        
        rxDecoded = vitdec(rxBits, trellis, 34, 'trunc', 'hard');
        ber_coded(m,n) = mean(data ~= rxDecoded(1:N));
    end
end

% --- Plot ---
figure;
markers = {'-ob', '-or', '-og', '-ok'};
for m = 1:length(M_values)
    semilogy(EbN0dB, ber_coded(m,:), markers{m}, 'LineWidth', 1.5); hold on;
end
grid on; legend('BPSK','QPSK','8-PSK','16-PSK');
title('Q3: Modulation Comparison (Rate 1/2, AWGN)');
xlabel('Eb/No (dB)'); ylabel('BER');