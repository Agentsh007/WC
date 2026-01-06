clc; clear; close all;

%% ========= Source bits: random OR text =========
useRandom = false;        
if useRandom
    rng(42);            
    Nbits   = 10000;     
    tx_bits = randi([0 1], 1, Nbits);
else
    txt1    = 'Information and communication engineering';
    symbols = double(txt1);                        
    bits8   = de2bi(symbols, 8, 'left-msb');       
    tx_bits = reshape(bits8, 1,[]);               
end

%% ========== Settings ==========
SNR           = 0:2:25;                      
M             = 16;           % 16-FSK
bps           = log2(M);
colors        = lines(3);     % 3 channels
channel_types = {'AWGN', 'Rayleigh', 'Rician'};  
K             = 10;           % Rician K-factor

% --- FSK Specific Settings ---
freq_sep      = 100;          % ফ্রিকোয়েন্সি সেপারেশন (Hz)
nsamp         = 16;           % প্রতি সিম্বলে স্যাম্পল সংখ্যা (Samples per symbol)
Fs            = M * freq_sep; % স্যাম্পলিং রেট (Nyquist মেনে চলার জন্য যথেষ্ট বড় হতে হবে)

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

%% ========= M-FSK modulation ==========
% pskmod এর বদলে fskmod ব্যবহার করা হয়েছে
% এটি এখন একটি বড় সিগন্যাল তৈরি করবে (length = symbols * nsamp)
mod_signal = fskmod(tx_syms_int, M, freq_sep, nsamp, Fs);

%% ========= Loop over channels ==========
figure; hold on; grid on;
legtxt = cell(1, numel(channel_types));

for chIdx = 1:length(channel_types)
    chType = channel_types{chIdx};
    fprintf('=== Channel: %s ===\n', chType);
    BER = zeros(size(SNR));
    
    for i = 1:numel(SNR)
        EbNo = SNR(i);
        
        % FSK তে সিগন্যাল লম্বা হয়, তাই EbNo কনভার্ট করার সময় nsamp হিসাব করতে হয়
        snr_val = EbNo - 10*log10(nsamp); 
        
        switch chType
            case 'AWGN'
                rx_signal = awgn(mod_signal, snr_val, 'measured');
                
            case 'Rayleigh'
                % সিগন্যালের সাইজ অনুযায়ী h তৈরি করতে হবে
                h = (1/sqrt(2))*(randn(size(mod_signal)) + 1j*randn(size(mod_signal)));
                faded = h .* mod_signal;
                noisy = awgn(faded, snr_val, 'measured');
                rx_signal = noisy ./ h; % Equalization
                
            case 'Rician'
                s = sqrt(K / (K+1)); 
                sigma = sqrt(1 / (2*(K+1)));
                % সিগন্যালের সাইজ অনুযায়ী h তৈরি
                h = (s + sigma * randn(size(mod_signal))) + 1j * (sigma * randn(size(mod_signal)));
                faded = h .* mod_signal;
                noisy = awgn(faded, snr_val, 'measured');
                rx_signal = noisy ./ h; % Equalization
                
            otherwise
                error('Unknown channel type');
        end
        
        % --- Demodulation (FSK) ---
        % pskdemod এর বদলে fskdemod
        rx_syms_int  = fskdemod(rx_signal, M, freq_sep, nsamp, Fs);
        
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
title(sprintf('BER vs SNR - %d-FSK over Different Channels', M));
legend(legtxt, 'Location', 'southwest');
set(gca, 'YScale', 'log');  
ylim([1e-5 1]);