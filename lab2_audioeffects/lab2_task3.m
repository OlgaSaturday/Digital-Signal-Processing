% Алгоритм сжатия звука с использованием ДКП, 
% сохраняющий только 20 самых значимых коэффициентов
% для каждого фрейма

clearvars
clc

[sig_in,fs] = audioread ('test_signal.wav'); 
sig_in = sig_in';

num_coeff = 20;     % кол-во коэф-в ДКП 
f_size = 512;       % размер фрейма 
h_size = f_size/2;  % перекрытие фреймов 
N_frames = floor(length(sig_in)/h_size); 
sig_out = zeros(1,N_frames*h_size);

% Окно анализа 
w_a = hamming(f_size+2)';
w_a = w_a(2:end-1); 

% Окно синтеза 
w_pr = hann(f_size+2)'; 
w_pr = w_pr(2:end-1); 
w_s = w_pr./w_a; 

% Буферы 
input_buffer = zeros(1,f_size); 
output_buffer = zeros(1,f_size); 

% Цикл обработки 
for i = 1:N_frames 
    % Анализ 
    i_beg = (i-1)*h_size+1; 
    i_end = (i-1)*h_size+h_size; 
    frame = sig_in(i_beg:i_end); 
    input_buffer=[input_buffer(h_size+1:f_size) frame]; 
    frame = input_buffer.*w_a; 
    dct_coeff = dct(frame);             % ДКП
    
    %Сортировка в порядке убывания и отбор num_coeff наибольших коэффициентов 
    [~,idx] = sort(abs(dct_coeff),'descend');     % возвращаются только индексы отсортированных значений
    dct_compressed = zeros(size(dct_coeff)); 
    dct_compressed(idx(1:num_coeff)) = dct_coeff(idx(1:num_coeff)); % Только n coefs 
    frame_new = idct(dct_compressed); % Обратное ДКП 
    
    % Синтез (схема OLA - Overlap and add) 
    rec_frame = frame_new.*w_s; 
    % схема OLA 
    output_buffer = output_buffer + rec_frame; 
    sig_out(i_beg:i_end) = output_buffer(1:h_size); 
    output_buffer = [output_buffer(h_size+1:f_size) zeros(1, h_size)]; 
end 

audiowrite('dct.wav', sig_out, fs);

% График
figure;
subplot (1, 2, 1)
plot(sig_in);
title('Input Signal', 'FontName', 'Times New Roman', 'FontSize', 14); 
subplot (1, 2, 2)
plot(sig_out);
title('Compressed Signal', 'FontName', 'Times New Roman', 'FontSize', 14); 

% Спектрограмма
frame_size = 1024;              % размер фрейма
overlap = 256;                  % размер перекрытия, 0.25*frame_size
dBRange = [-65 15];             % ограничение палитры в дБ

figure;
subplot (1, 2, 1);
specgram(sig_in, frame_size, fs, [], overlap);
set(gca, 'FontName', 'Times New Roman', 'FontSize', 14);
xlabel('Время (секунды)');
ylabel('Частота (Гц)');
title('Spectrogram of Input Signal'); 
caxis(dBRange);
colorbar;

subplot (1, 2, 2);
specgram(sig_out, frame_size, fs, [], overlap);
set(gca, 'FontName', 'Times New Roman', 'FontSize', 14);
xlabel('Время (секунды)');
ylabel('Частота (Гц)');
title('Spectrogram of Compressed Signal'); 
caxis(dBRange);
colorbar;
