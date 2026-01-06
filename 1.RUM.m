clc; 
clear all;     
close all;

binseq = [1 0 0 1 1 0 1 0 1 1];
num_bits = 10;

fs = 100;
t = 0:1/fs:1;
eb = 1;
tb = 1;
nc = 4;
fc = nc/tb;
wc = 2*pi*fc;
ac = 1;
xc = cos(wc*t);


%figure
%plot(t, xc*ac)
%title('Carrier Signal')
%xlabel(' time s ');
%ylabel( ' amplitude ' );


tx = [];
for i = 1: num_bits
    if binseq(i) == 1
        tx = [tx sqrt(2*eb/tb)*xc];
    else
        tx = [tx -sqrt(2*eb/tb)*xc];
    end
end



snr = 0.0001;
signal_power = mean(tx.^2);
noise_power = signal_power/(10^(snr/10));
noise_signal = sqrt(noise_power/2)*randn(size(tx));
rx_awgn = tx + noise_signal;


figure(2)
subplot(2,1,1)
plot(1:length(tx),tx)
title('BPSK signal')
subplot(2,1,2)
plot(1:length(rx_awgn),rx_awgn)
title('BPSK Signal with noise ')


LO = sqrt(2/tb)*cos(2*pi*fc*t);
binseqdet = [];
cs = [];
for n=1:1:num_bits
    temp = rx_awgn([(n-1)*101+1:1:(n-1)*101+101]);
    s = sum(temp.*LO); 
    cs = [cs s];
    if(s>0)
        binseqdet = [binseqdet 1];
    else
        binseqdet = [binseqdet 0];
    end
end

figure
%subplot(2,2,1)
stem(cs)
title('Output of the correlation receiver')

figure
subplot(2,1,1)
%scatter(cs,zeros(1,num_bits))
%title('Signal-space diagram for the PSK signal');
%subplot(2,2,3)
stem(binseq)
title('Transmitted binary sequence')

subplot(2,1,2)
stem(binseqdet)
title('Detected binary sequence')

Bit_error = sum(abs(binseqdet - binseq))








