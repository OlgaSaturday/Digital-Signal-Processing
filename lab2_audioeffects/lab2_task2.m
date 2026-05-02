% "Роботизированный голос"
% Размер фрейма f_size = 512

clearvars
clc

f_size = 512;
h_size = [0.25*f_size 0.5*f_size 0.75*f_size];  % перекрытие фреймов
[signal, fs] = audioread ("test_signal.wav");
signal = signal';


f_robot = round(fs/f_size);

% Окно анализа 
w_a = hamming(f_size+2)';   %+2???????
w_a = w_a(2:end-1); 

% Окно синтеза 
w_pr = hann(f_size+2)'; 
w_pr = w_pr(2:end-1); 
w_s = w_pr./w_a; 

k = [1.5 1 0.5]; 

robotized = RobotizeSignal (signal, h_size(2), f_size, w_a, w_s, k(2));
robotized_25 = RobotizeSignal (signal, h_size(1), f_size, w_a, w_s, k(1));
robotized_75 = RobotizeSignal (signal, h_size(3), f_size, w_a, w_s, k(3));

audiowrite('robotized.wav', robotized, fs);

% График
figure;
subplot (2, 2, 1)
plot(signal);
title('Input Signal', 'FontName', 'Times New Roman', 'FontSize', 14); 
subplot (2, 2, 2)
plot(robotized);
title ('Output Signal, h_{size} = 0.5*f_{size}', 'FontName', 'Times New Roman', 'FontSize', 14)
subplot (2, 2, 3)
plot(robotized_25);
title ('Output Signal, h_{size} = 0.25*f_{size}', 'FontName', 'Times New Roman', 'FontSize', 14)
subplot (2, 2, 4)
plot(robotized_75);
title ('Output Signal, h_{size} = 0.75*f_{size}', 'FontName', 'Times New Roman', 'FontSize', 14)

% Спектрограмма
frame_size = 1024;              % размер фрейма
overlap = 256;                  % размер перекрытия, 0.25*frame_size
dBRange = [-65 15];             % ограничение палитры в дБ

figure;
subplot (2, 2, 1);
specgram(signal, frame_size, fs, [], overlap);
set(gca, 'FontName', 'Times New Roman', 'FontSize', 14);
xlabel('Время (секунды)');
ylabel('Частота (Гц)');
title('Spectrogram of Input Signal'); 
caxis(dBRange);
colorbar;

subplot (2, 2, 2);
specgram(robotized, frame_size, fs, [], overlap);
set(gca, 'FontName', 'Times New Roman', 'FontSize', 14);
xlabel('Время (секунды)');
ylabel('Частота (Гц)');
title('Spectrogram of Robotized Signal, h_{size} = 0.5*f_{size}'); 
caxis(dBRange);
colorbar;

subplot (2, 2, 3);
specgram(robotized_25, frame_size, fs, [], overlap);
set(gca, 'FontName', 'Times New Roman', 'FontSize', 14);
xlabel('Время (секунды)');
ylabel('Частота (Гц)');
title('Spectrogram of Robotized Signal, h_{size} = 0.25*f_{size}'); 
caxis(dBRange);
colorbar;

subplot (2, 2, 4);
specgram(robotized_75, frame_size, fs, [], overlap);
set(gca, 'FontName', 'Times New Roman', 'FontSize', 14);
xlabel('Время (секунды)');
ylabel('Частота (Гц)');
title('Spectrogram of Robotized Signal, h_{size} = 0.75*f_{size}'); 
caxis(dBRange);
colorbar;

function [robotized] = RobotizeSignal (signal, h_size, f_size, w_a, w_s, k)
    % Буферы 
    input_buffer = zeros(1,f_size); 
    output_buffer = zeros(1,f_size); 
    
    % Цикл обработки 
    N_frames = floor(length(signal)/h_size);
    for i = 1:N_frames 
        % Анализ 
        i_beg = (i-1)*k*h_size+1; 
        i_end = (i-1)*k*h_size+k*h_size;
        frame = signal(i_beg:i_end); 
        input_buffer=[input_buffer(k*h_size+1:f_size) frame]; 
        frame = input_buffer.*w_a; 
    
        Y = fft (frame);      % надо брать половину
        amplitude = abs(Y);   % амплитудная составляющая
        phase = angle(Y);     % фазовая составляющая
    
        y = amplitude .* exp(0);  % |X(k)|*e^0
        frame_new = ifft(y);
        
        % Синтез (схема OLA - Overlap and add) 
        rec_frame = frame_new.*w_s; 
        % схема OLA 
        output_buffer = output_buffer + rec_frame; 
        robotized(i_beg:i_end) = output_buffer(1:h_size); 
        output_buffer = [output_buffer(h_size+1:f_size) zeros(1, h_size)];
    end 
end