
clc;   clear;   close all;  

%% To generate an AM waveform, we can use the following MATLAB code:

Fs = 256*1e3        % Sampling frequency 256KHz (samples per second) 
dt = 1/Fs;          % Sampling interval 
%N = 256;
 
 %% For one cycle get time period
 Fc = 10000;         % Sine wave frequency (hertz) of carrier signal
 Fm = 1000;         % Sine wave frequency (hertz) of modulating signal
 xc = [];           xm = [];    
 wc = 2*pi*Fc;      wm = 2*pi*Fm;   
 % time step for one time period 
 % Carrier Signal
 Vc = 10
 StopTime = 0.005;   % seconds 
 tt = 0:dt:StopTime; % seconds
 xc = sin(2*pi*Fc*tt);
 figure(1)
 plot(tt, Vc*xc,'k--o');    grid on;
 title('Carrier Signal')
xlabel(' time s ');
ylabel( ' amplitude ' );

% Modulating Signal
Vm = 8
 StopTime = 0.005; % seconds 
 t = 0:dt:StopTime; % seconds
 xm = sin(2*pi*Fm*t);
 figure(2)
 plot(t, Vm*xm,'b--o');    grid on;
 title('Modulating Signal')
xlabel(' time s ');
ylabel( ' amplitude ' );

%% AM generation
Modulation_index = Vm/Vc
Modulation_percentage = Modulation_index*100
x_AM = Vc*xc + Vm*xm.*xc;

figure(5)
plot(tt, x_AM);    grid on;
title('Amplitude Modulated Signal')
xlabel(' time s ');
ylabel( ' amplitude ' ); 
 
%% AM demodulation (envelop detection )

xam_Dmod = Vm*Vc*xm + (((Modulation_index*Vc)/2)^2)*cos(wm*tt);
%xam_Dmod = Vm*Vc*xm + ((Vm/2)^2)*cos(2*wm*tt);

figure(6)
plot(tt, xam_Dmod, 'b--o' );    grid on;
xlabel(' time s ');
ylabel( ' amplitude ' );








