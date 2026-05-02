clearvars
clc

f_start = 10000;    % сдвиг по частоте ЧМ-сигнала, Гц
f = 4;              % частота ЧМ-сигнала, Гц
amp = 4000;         % амплитуда ЧМ-сигнала, Гц

[signal, fs] = audioread ("test_signal.wav");
info = audioinfo("test_signal.wav");
T = info.Duration;  % длительность ЧМ-сигнала, секунды
t = 0:1/fs:T;       % дискретное время


% убывающая гипербола
%f_hyp_down = f./(1+t/T);                       % чем меньше множитель при f, тем больше волн на спектрограмме
frc_down = amp * f./(1+t/T) + f_start - 20000;  % вектор частот согласно ф-ции Гаусса
phase_cumsum_down = cumsum(frc_down/fs);        % мгновенная фаза через cumsum 
fm_signal_down = sin(2*pi.*phase_cumsum_down);  % ЧМ-сигнал
signal_down = sin(2*pi*cumsum(frc_down)/fs);

% возрастающая гипербола
%f_hyp_up = -1.2*f./(1+t/T) +20000;             % чем меньше множитель при f, тем больше волн на спектрограмме
frc_up = amp * (-1.2)*f./(1+t/T) + f_start;     % вектор частот согласно ф-ции Гаусса
phase_cumsum_up = cumsum(frc_up/fs);            % мгновенная фаза через cumsum 
fm_signal_up = sin(2*pi.*phase_cumsum_up);      % ЧМ-сигнал
signal_up = sin(2*pi*cumsum(frc_up)/fs);

figure;
subplot (2, 1, 1)
plot(t, frc_down);
hold on;
plot(t, frc_up);
legend ('Убывающая гипербола', 'Возрастающая гипербола')

signal_hyp = signal_down + signal_up;
audiowrite ("hyp_freq_mod.wav", signal_hyp, fs)

% Спектрограмма
frame_size = 1024;              % размер фрейма
overlap = 256;                  % размер перекрытия, 0.25*frame_size
dBRange = [-65 15];             % ограничение палитры в дБ

subplot (2, 1, 2)
specgram(signal_hyp, frame_size, fs, [], overlap);
set(gca, 'FontName', 'Times New Roman', 'FontSize', 14);
xlabel('Время (секунды)');
ylabel('Частота (Гц)');
title('Spectrogram of Frequency Modulated Signal'); 
caxis(dBRange);
colorbar;