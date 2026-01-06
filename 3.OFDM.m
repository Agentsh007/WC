% *OFDM*
clc;
clear all;
close all;

block_size= 8;
cp_length=ceil(0.3*block_size);
num_of_ifft_points= block_size;
num_of_fft_points= block_size;
                                                                                                                          
num_of_blocks=4;
data= randi([0 3],block_size,num_of_blocks);
modulated_data=pskmod(data,4,pi/4);

ifft_data_matrix=zeros(block_size,num_of_blocks);

for i=1:num_of_blocks
    ifft_data_matrix(:,i)=ifft(modulated_data(:,i),num_of_ifft_points);
end

cp_start=block_size-cp_length+1;
cp_end=block_size;
ifft_data_with_cp=zeros(block_size+cp_length,num_of_blocks);
for i=1:num_of_blocks
    actual_cp=ifft_data_matrix(cp_start:cp_end,i);
    ifft_data_with_cp(:,i)=[actual_cp; ifft_data_matrix(:,i)];
end

transmit_data=ifft_data_with_cp(:);
received_data= awgn(transmit_data,20,"measured");

received_signal_matrix= reshape(received_data,block_size+cp_length,num_of_blocks);

received_signal_matrix(1:cp_length,:)=[];

fft_data_matrix=zeros(block_size,num_of_blocks);
for i=1:num_of_blocks
    fft_data_matrix(:,i)=fft(received_signal_matrix(:,i),num_of_fft_points);
end

demodulated_data=pskdemod(fft_data_matrix,4,pi/4);

%disp(fft_data_matrix);
%disp(received_signal_matrix);
%disp(received_data);
%disp(transmit_data);
%disp(ifft_data_with_cp);
%disp(ifft_data_matrix);
disp("Original Data");
disp(data);
disp('Modulated Data');
disp(modulated_data);
disp('Demodulated DAta');
disp(demodulated_data);

figure;

subplot(3,3,1);
stem(data(:),'filled');
title('Original Data (symbols)');
xlabel('Index'); ylabel('Symbol value');

subplot(3,3,2);
plot(real(modulated_data(:)),imag(modulated_data(:)),'o');
title('Modulated Data Constellation');
xlabel('In-Phase'); ylabel('Quadrature'); grid on;

subplot(3,3,3);
plot(real(ifft_data_matrix(:)));
title('IFFT Data (time domain)');
xlabel('Sample index'); ylabel('Amplitude');

subplot(3,3,4);
plot(real(transmit_data));
title('Transmit Data with CP');
xlabel('Sample index'); ylabel('Amplitude');

subplot(3,3,5);
plot(real(received_data));
title('Received Data (with AWGN)');
xlabel('Sample index'); ylabel('Amplitude');

subplot(3,3,6);
plot(real(fft_data_matrix(:)),imag(fft_data_matrix(:)),'x');
title('FFT Data Constellation (after CP removal)');
xlabel('In-Phase');
ylabel('Quadrature'); grid on;

subplot(3,3,7);
stem(demodulated_data(:),'filled');
title('Demodulated Data');
xlabel('Index'); ylabel('Symbol value');