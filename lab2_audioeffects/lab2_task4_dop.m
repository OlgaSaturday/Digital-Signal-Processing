% Эффект «вибрато»

clearvars
clc

[x,fs] = audioread ('test_signal.wav');
x = x';
N = length(x);
y = zeros (1, N);
d = zeros (1, N);
% M_avg = 5;
% W = 0.015;
% f = 20;
% 
% for n = 1:N
%     d(n) = M_avg + W * sin (mod(((2*pi*f*(n-1))/fs), 2*pi));
%     %y(n) = x(n - floor(d(n)) + 1);
%     int_d = floor(d(n));
%     frac_d = rem(d(n), 1);
%     y(n) = x(max(n-int_d,1)) * frac_d + x(max(n-int_d,1)) * (1-frac_d);
%     %y(n) = x (max((n - (floor(d(n)) - 1)), 1)) * rem(d(n),1) + x (max((n - floor(d(n))), 1)) * (1 - rem(d(n),1));
% end

M_avg = 3;
W = 50;
fc = 10;
phase = 0;

for n = 1:N
    d(n) = M_avg + W * sin(phase);
    int_d = floor(d(n));
    frac_d = rem(d(n), 1);
    if (n-int_d-1 < 1) || (n-int_d > N)
        y(n) = x(n);
    else
        y(n) = x(n-int_d-1) * frac_d + x(n-int_d) * (1-frac_d);
    end
    phase = mod(phase + 2*pi*fc/fs, 2*pi);
end



audiowrite('vibrato.wav', y, fs);

% % График
% figure;
% subplot (1, 2, 1)
% plot(x);
% title('Input Signal', 'FontName', 'Times New Roman', 'FontSize', 14); 
% subplot (1, 2, 2)
% plot(y);
% title('Processed Signal', 'FontName', 'Times New Roman', 'FontSize', 14); 

% Спектрограмма
frame_size = 1024;              % размер фрейма
overlap = 256;                  % размер перекрытия, 0.25*frame_size
dBRange = [-65 15];             % ограничение палитры в дБ

figure;
subplot (2, 1, 1);
specgram(x, frame_size, fs, [], overlap);
set(gca, 'FontName', 'Times New Roman', 'FontSize', 14);
xlabel('Время (секунды)');
ylabel('Частота (Гц)');
title('Spectrogram of Input Signal'); 
caxis(dBRange);
colorbar;

subplot (2, 1, 2);
specgram(y, frame_size, fs, [], overlap);
set(gca, 'FontName', 'Times New Roman', 'FontSize', 14);
xlabel('Время (секунды)');
ylabel('Частота (Гц)');
title('Spectrogram of Processed Signal'); 
caxis(dBRange);
colorbar;
