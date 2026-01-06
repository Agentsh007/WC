clc; clear; close all;

% --- Parameters ---
N = 50000; EbN0dB = 0:12;
M = 4; k = log2(M); % Fixed QPSK
trellis = poly2trellis(7, [171 133]); % Fixed Rate 1/2

channels = {'AWGN', 'Rician', 'Rayleigh'};
ber_coded = zeros(3, length(EbN0dB));

% Generate Data Once
data = randi([0 1], N, 1);
ccEncoded = convenc(data, trellis);
encLen = length(ccEncoded);
pad = mod(-encLen, k);
if pad>0; ccEncoded=[ccEncoded; zeros(pad,1)]; end
txSym = pskmod(bi2de(reshape(ccEncoded, k, []).','left-msb'), M);
L = length(txSym);

for c = 1:length(channels)
    chan = channels{c};
    
    % Generate Fading Coefficient 'h'
    if strcmp(chan, 'AWGN')
        h = ones(L, 1);
    elseif strcmp(chan, 'Rayleigh')
        h = (randn(L,1) + 1j*randn(L,1))/sqrt(2);
    elseif strcmp(chan, 'Rician')
        K = 3; % Rician Factor
        s = sqrt(K/(K+1)); sig = sqrt(1/(K+1));
        h = s + sig*(randn(L,1) + 1j*randn(L,1))/sqrt(2);
    end
    
    for n = 1:length(EbN0dB)
        SNR = EbN0dB(n) + 10*log10(k*0.5); % Rate is 0.5
        
        % Channel Effect: y = hx + n
        rxFaded = h .* txSym;
        rxNoisy = awgn(rxFaded, SNR, 'measured');
        
        % Equalization: y/h
        rxEq = rxNoisy ./ h;
        
        rxDec = pskdemod(rxEq, M);
        rxBits = de2bi(rxDec, k, 'left-msb').'; rxBits = rxBits(:);
        rxBits = rxBits(1:encLen);
        
        rxDecoded = vitdec(rxBits, trellis, 34, 'trunc', 'hard');
        ber_coded(c,n) = mean(data ~= rxDecoded(1:N));
    end
end

% --- Plot ---
figure; 
semilogy(EbN0dB, ber_coded(1,:), '-ob'); hold on;
semilogy(EbN0dB, ber_coded(2,:), '-og');
semilogy(EbN0dB, ber_coded(3,:), '-or'); grid on;
legend(channels); title('Q2: Channel Comparison (QPSK, Rate 1/2)');
xlabel('Eb/No (dB)'); ylabel('BER');