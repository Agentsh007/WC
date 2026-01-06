clc; clear; close all;

%% ========= 1. Input Data Setup =========
% আমরা টেক্সট ডেটা ব্যবহার করছি
txt1    = 'Information and communication engineering';
symbols = double(txt1);                        
bits8   = de2bi(symbols, 8, 'left-msb');       
tx_bits_original = reshape(bits8, 1,[]); % মূল বিট স্ট্রিম

%% ========= 2. Settings =========
SNR           = 0:2:25;  % SNR রেঞ্জ
M_list        = [2, 4, 8, 16]; % BPSK, QPSK, 8-PSK, 16-PSK
mod_names     = {'BPSK', 'QPSK', '8-PSK', '16-PSK'};
colors        = {'b-o', 'r-s', 'g-^', 'k-d'}; % গ্রাফের জন্য আলাদা রং

figure; hold on; grid on;

%% ========= 3. Loop over Modulations =========
for mIdx = 1:length(M_list)
    M = M_list(mIdx);   % বর্তমান মডুলেশন অর্ডার (যেমন 2, 4, 8, 16)
    bps = log2(M);      % প্রতি সিম্বলে কয়টি বিট (1, 2, 3, 4)
    
    fprintf('Simulating %s ...\n', mod_names{mIdx});
    
    % --- (ক) প্যাডিং (Padding) ---
    % বিট সংখ্যা bps দিয়ে ভাগ না গেলে শূন্য যোগ করতে হবে
    remBits = mod(numel(tx_bits_original), bps);
    if remBits == 0
        tx_bits = tx_bits_original;
    else
        pad = zeros(1, bps - remBits);
        tx_bits = [tx_bits_original, pad];
    end
    
    % --- (খ) মডুলেশন ---
    tx_bits_mat = reshape(tx_bits, [], bps);
    tx_syms_int = bi2de(tx_bits_mat, 'left-msb'); 
    mod_syms    = pskmod(tx_syms_int, M, 0, 'gray');
    
    % --- (গ) চ্যানেল এবং BER ক্যালকুলেশন ---
    BER = zeros(size(SNR));
    for i = 1:length(SNR)
        % আমরা এখানে শুধু AWGN চ্যানেল ব্যবহার করছি তুলনা করার জন্য
        rx_signal = awgn(mod_syms, SNR(i), 'measured');
        
        % ডিমডুলেশন
        rx_syms_int = pskdemod(rx_signal, M, 0, 'gray');
        rx_bits_mat = de2bi(rx_syms_int, bps, 'left-msb');
        rx_bits_all = reshape(rx_bits_mat, 1, []);
        
        % প্যাডিং বাদ দিয়ে অরিজিনাল সাইজে আনা
        rx_bits_final = rx_bits_all(1:numel(tx_bits));
        
        % এরর চেক করা
        [~, ber] = biterr(tx_bits, rx_bits_final);
        BER(i) = ber;
    end
    
    % --- (ঘ) প্লট করা ---
    semilogy(SNR, BER, colors{mIdx}, 'LineWidth', 1.5, 'MarkerSize', 8);
end

%% ========= 4. Graph Decoration =========
title('BER Comparison: BPSK vs QPSK vs 8-PSK vs 16-PSK');
xlabel('SNR (dB)');
ylabel('Bit Error Rate (BER)');
legend(mod_names, 'Location', 'southwest');
ylim([1e-5 1]); % গ্রাফ দেখার সুবিধার জন্য লিমিট