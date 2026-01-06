% BER Simulation for 1/2-rate Convolutional Coded PSK and QAM
% Compare coded vs uncoded performance
% Modulation orders: M = 4, 8, 32
% Coding: Rate 1/2 convolutional code, trellis (7,5), K = 3
% Decoding: Viterbi (hard decisions, truncated)

clear; close all; clc;

%% Parameters
M_list     = [4, 8, 32];     % Modulation orders
EbN0_dB    = 0:2:20;         % Eb/N0 sweep (dB)
numBits    = 1e5;            % Information bits per run
trellis    = poly2trellis(3, [7 5]); % (7,5) octal, K=3
tblen      = 15;             % Traceback length ~ 5*K (for K=3)

%% Loop over schemes separately
for schemeType = ["PSK","QAM"]

    figure; hold on; grid on;
    legendEntries = {};

    for mIdx = 1:length(M_list)
        M = M_list(mIdx);
        k = log2(M);             % bits per symbol
        R = 1/2;                 % code rate

        ber_coded   = zeros(size(EbN0_dB));
        ber_uncoded = zeros(size(EbN0_dB));

        % Generate random information bits
        data = randi([0 1], numBits, 1);

        % Convolutional encoding (rate-1/2)
        encoded = convenc(data, trellis);    % length = 2*numBits

        % Pad encoded bits to be a multiple of k
        pad_len = mod(-numel(encoded), k);
        encoded_padded = [encoded; zeros(pad_len,1)];

        % Convert bits to integers (symbols)
        txSymIdx_coded = bi2de(reshape(encoded_padded, k, []).','left-msb');

        % Uncoded mapping (pad to multiple of k)
        pad_len_unc = mod(-numel(data), k);
        data_padded = [data; zeros(pad_len_unc,1)];
        txSymIdx_uncoded = bi2de(reshape(data_padded, k, []).','left-msb');

        % Modulate
        switch schemeType
            case "PSK"
                txSym_coded   = pskmod(txSymIdx_coded, M, 0, 'gray');
                txSym_uncoded = pskmod(txSymIdx_uncoded, M, 0, 'gray');
            case "QAM"
                txSym_coded   = qammod(txSymIdx_coded, M, 'gray');
                txSym_uncoded = qammod(txSymIdx_uncoded, M, 'gray');
        end

        % Sweep Eb/N0
        for i = 1:length(EbN0_dB)
            EbN0 = EbN0_dB(i);

            % Convert Eb/N0 to SNR for AWGN
            SNR_dB_coded   = EbN0 + 10*log10(R * k);
            SNR_dB_uncoded = EbN0 + 10*log10(1 * k);

            % AWGN channel
            rxSym_coded   = awgn(txSym_coded,   SNR_dB_coded,   'measured');
            rxSym_uncoded = awgn(txSym_uncoded, SNR_dB_uncoded, 'measured');

            % Demodulate back to integers
            switch schemeType
                case "PSK"
                    rxSymIdx_coded   = pskdemod(rxSym_coded, M, 0, 'gray');
                    rxSymIdx_uncoded = pskdemod(rxSym_uncoded, M, 0, 'gray');
                case "QAM"
                    rxSymIdx_coded   = qamdemod(rxSym_coded, M, 'gray');
                    rxSymIdx_uncoded = qamdemod(rxSym_uncoded, M, 'gray');
            end

            % Convert integers back to bits
            rxBits_full_coded = de2bi(rxSymIdx_coded, k, 'left-msb');
            rxBits_full_coded = rxBits_full_coded.'; rxBits_full_coded = rxBits_full_coded(:);
            rxBits_coded = rxBits_full_coded(1:end - pad_len);

            rxBits_full_uncoded = de2bi(rxSymIdx_uncoded, k, 'left-msb');
            rxBits_full_uncoded = rxBits_full_uncoded.'; rxBits_full_uncoded = rxBits_full_uncoded(:);
            rxBits_uncoded = rxBits_full_uncoded(1:end - pad_len_unc);

            % Viterbi decoding (coded)
            decoded = vitdec(rxBits_coded, trellis, tblen, 'trunc', 'hard');

            % BER coded (discard tail)
            L_valid = numel(decoded) - tblen;
            ber_coded(i) = sum(data(1:L_valid) ~= decoded(1:L_valid)) / L_valid;

            % BER uncoded (direct compare)
            ber_uncoded(i) = sum(data(1:numel(rxBits_uncoded)) ~= rxBits_uncoded) / numel(rxBits_uncoded);
        end

        % Plot BER curves
        semilogy(EbN0_dB, ber_coded, '-o', 'DisplayName', sprintf('%s-%d coded', schemeType, M));
        semilogy(EbN0_dB, ber_uncoded, '--s', 'DisplayName', sprintf('%s-%d uncoded', schemeType, M));
    end

    xlabel('Eb/N0 (dB)');
    ylabel('Bit Error Rate (BER)');
    title(sprintf('BER Performance of %s with 1/2-rate CC (M=4,8,32)', schemeType));
    legend('Location','southwest');
    set(gca,'YScale','log');
    yticks(10.^(-5:0)); % show ticks as 10^-n
    ylim([1e-5 1]);
end