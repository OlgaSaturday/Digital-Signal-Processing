% Эффект «многократное эхо»

clearvars
clc

t_delay = 0.35; 
g_dry = 0.65;
g_wet = 0.95;
g_fb = 0.4;

[x,fs] = audioread ('test_signal.wav');
N = length(x);
y = zeros (1, N);
d = zeros (1, N);
n_delay = floor(t_delay*fs);

for n = 1:N
    if n > n_delay
        d(n) = x(n-n_delay) + g_fb * d(n-n_delay);
    else
        d(n) = 0;
    end
    y(n) = g_dry * x(n) + g_wet * d(n);
    %y(n) = x(n)*g_dry + (x(n)+(x(n-1)*g_fb))*g_wet;
end

audiowrite('echo.wav', y, fs);

% График
figure;
subplot (1, 2, 1)
plot(x);
title('Input Signal', 'FontName', 'Times New Roman', 'FontSize', 14); 
subplot (1, 2, 2)
plot(y);
title('Processed Signal', 'FontName', 'Times New Roman', 'FontSize', 14); 

% Спектрограмма
frame_size = 1024;              % размер фрейма
overlap = 256;                  % размер перекрытия, 0.25*frame_size
dBRange = [-65 15];             % ограничение палитры в дБ

figure;
subplot (1, 2, 1);
specgram(x, frame_size, fs, [], overlap);
set(gca, 'FontName', 'Times New Roman', 'FontSize', 14);
xlabel('Время (секунды)');
ylabel('Частота (Гц)');
title('Spectrogram of Input Signal'); 
caxis(dBRange);
colorbar;

subplot (1, 2, 2);
specgram(y, frame_size, fs, [], overlap);
set(gca, 'FontName', 'Times New Roman', 'FontSize', 14);
xlabel('Время (секунды)');
ylabel('Частота (Гц)');
title('Spectrogram of Processed Signal'); 
caxis(dBRange);
colorbar;
