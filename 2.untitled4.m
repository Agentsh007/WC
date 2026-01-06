clc; clear; close all;

%% ========= 1. Source bits: random OR text =========
% ভালো গ্রাফ পাওয়ার জন্য 'useRandom = true' রাখা ভালো।
useRandom = true;        

if useRandom
    rng(42);            
    Nbits   = 100000;  % ১ লক্ষ বিট (মসৃণ গ্রাফের জন্য বাড়ানো হলো)
    tx_bits_original = randi([0 1], 1, Nbits);
else
    txt1    = 'Information and communication engineering';
    symbols = double(txt1);                        
    bits8   = de2bi(symbols, 8, 'left-msb');       
    tx_bits_original = reshape(bits8, 1,[]);               
end

%% ========== 2. Settings ==========
SNR           = 0:2:25;                      
M_list        = [2, 4, 8, 16];  % এখন আমরা ৪টি মডুলেশন টেস্ট করব
mod_names     = {'BPSK', 'QPSK', '8-PSK', '16-PSK'};
colors        = {'b-o', 'r-s', 'g-^', 'k-d'}; % ৪টি মডুলেশনের জন্য ৪টি রং

channel_types = {'AWGN', 'Rayleigh', 'Rician'};  
K             = 10;  % Rician K-factor

% উইন্ডো সাইজ একটু বড় করা হলো যাতে ৩টি গ্রাফ আঁটে
figure('Position', [100, 100, 1400, 500]); 

%% ========= 3. Outer Loop: Channels =========
for chIdx = 1:length(channel_types)
    chType = channel_types{chIdx};
    
    % --- সাব-প্লট তৈরি (৩টি গ্রাফ পাশাপাশি) ---
    subplot(1, 3, chIdx);
    hold on; grid on;
    title(['Channel: ' chType]);
    xlabel('SNR (dB)'); 
    ylabel('BER');
    set(gca, 'YScale', 'log'); % লগ স্কেল
    
    fprintf('=== Simulating Channel: %s ===\n', chType);
    
    %% ========= 4. Inner Loop: Modulations =========
    for mIdx = 1:length(M_list)
        M   = M_list(mIdx);
        bps = log2(M);
        
        % --- (ক) প্যাডিং (Padding) ---
        % বিট সংখ্যা bps দিয়ে ভাগ না গেলে শূন্য যোগ করতে হবে
        % এটি এখন লুপের ভেতরে কারণ bps পরিবর্তন হচ্ছে
        remBits = mod(numel(tx_bits_original), bps);
        if remBits == 0
            tx_bits = tx_bits_original;
            validBits = numel(tx_bits);
        else
            pad = zeros(1, bps - remBits);
            tx_bits = [tx_bits_original, pad];
            validBits = numel(tx_bits_original);
        end
        
        % --- (খ) মডুলেশন ---
        tx_bits_mat = reshape(tx_bits, [], bps);
        tx_syms_int = bi2de(tx_bits_mat, 'left-msb'); 
        mod_syms    = pskmod(tx_syms_int, M, 0, 'gray');
        
        % --- (গ) চ্যানেল এবং BER ক্যালকুলেশন ---
        BER = zeros(size(SNR));
        
        for i = 1:length(SNR)
            EbNo = SNR(i);
            
            % --- চ্যানেল অনুযায়ী নয়েজ মেশানো ---
            switch chType
                case 'AWGN'
                    rx_signal = awgn(mod_syms, EbNo, 'measured');
                    
                case 'Rayleigh'
                    % Rayleigh Fading Generation (আপনার কোড অনুযায়ী)
                    h = (1/sqrt(2))*(randn(size(mod_syms)) + 1j*randn(size(mod_syms)));
                    faded = h .* mod_syms;
                    noisy = awgn(faded, EbNo, 'measured');
                    rx_signal = noisy ./ h; % Equalization
                    
                case 'Rician'
                    % Rician Fading Generation (আপনার কোড অনুযায়ী)
                    s = sqrt(K / (K+1)); 
                    sigma = sqrt(1 / (2*(K+1)));
                    h = (s + sigma * randn(size(mod_syms))) + 1j * (sigma * randn(size(mod_syms)));
                    faded = h .* mod_syms;
                    noisy = awgn(faded, EbNo, 'measured');
                    rx_signal = noisy ./ h; % Equalization
            end
            
            % --- (ঘ) ডিমডুলেশন ---
            rx_syms_int = pskdemod(rx_signal, M, 0, 'gray');
            rx_bits_mat = de2bi(rx_syms_int, bps, 'left-msb');
            rx_bits_all = reshape(rx_bits_mat, 1, []);
            
            % রিকভার করা বিট (প্যাডিং বাদ দিয়ে)
            rx_bits_final = rx_bits_all(1:validBits);
            
            % BER ক্যালকুলেশন
            [~, ber] = biterr(tx_bits_original, rx_bits_final);
            BER(i) = ber;
        end
        
        % --- প্লট করা (প্রতিটি মডুলেশনের জন্য রেখা) ---
        semilogy(SNR, BER, colors{mIdx}, 'LineWidth', 1.5, 'MarkerSize', 6);
    end
    
    % প্রতিটি গ্রাফের লেজেন্ড সেট করা
    legend(mod_names, 'Location', 'southwest');
    ylim([1e-5 1]); % গ্রাফ সুন্দর দেখার জন্য লিমিট
end