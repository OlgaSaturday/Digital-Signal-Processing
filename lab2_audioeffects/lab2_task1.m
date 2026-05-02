% Функция генерации ЧМ сигнала с изменяющейся во времени частотой по произвольному закону
% function [y_sin] = FM_sig (f_start, freq, t, amp) 

clearvars
clc

f_start = 10000;    % сдвиг по частоте ЧМ-сигнала, Гц
f = 4;              % частота ЧМ-сигнала, Гц
amp = 4000;         % амплитуда ЧМ-сигнала, Гц

[signal, fs] = audioread ("test_signal.wav");
info = audioinfo("test_signal.wav");
T = info.Duration;  % длительность ЧМ-сигнала, секунды
t = 0:1/fs:T;       % дискретное время

fm_signal = FM_sig (f_start, f, t, amp, fs);
audiowrite ("frequency_modulated.wav", fm_signal, fs)


% Спектрограмма
frame_size = 1024;              % размер фрейма
overlap = 256;                  % размер перекрытия, 0.25*frame_size
dBRange = [-65 15];             % ограничение палитры в дБ

figure;
% subplot (2, 1, 1);
% specgram(signal, frame_size, fs, [], overlap);
% set(gca, 'FontName', 'Times New Roman', 'FontSize', 14);
% xlabel('Время (секунды)');
% ylabel('Частота (Гц)');
% title('Spectrogram of Input Signal'); 
% caxis(dBRange);
% colorbar;
% 
% subplot (2, 1, 2);
specgram(fm_signal, frame_size, fs, [], overlap);
set(gca, 'FontName', 'Times New Roman', 'FontSize', 14);
xlabel('Время (секунды)');
ylabel('Частота (Гц)');
title('Spectrogram of Frequency Modulated Signal'); 
caxis(dBRange);
colorbar;


function [fm_signal] = FM_sig (f_start, f, t, amp, fs)
        frc = amp * gaussmf (t, [f, 0.05]) + f_start;   % вектор частот согласно ф-ции Гаусса
        phase_cumsum = cumsum(frc/fs);                  % мгновенная фаза через cumsum 
        fm_signal = sin(2*pi.*phase_cumsum);            % ЧМ-сигнал
end