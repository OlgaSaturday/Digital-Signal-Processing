% 10-полосный эквалайзер с использованием ДКП

clearvars
clc

[sig_in,fs] = audioread ('test_signal.wav'); 
sig_in = sig_in';

num_bands = 10;     % кол-во полос эквалайзера
num_coeff = 20;     % кол-во коэффициентов ДКП 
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

     % Эквалайзер
    band_width = floor(f_size / num_bands); % ширина каждой полосы
    band_gains = [0.1, 0.1, 0.4, 0.4, 0.5, 0.3, 0.8, 100.0, 0.9, 100.0]; % коэффициенты усиления для каждой полосы

    for band = 1:num_bands
        start_index = (band - 1) * band_width + 1;
        end_index = min(band * band_width, f_size); % обработка последней полосы

        % Усиление коэффициентов ДКП внутри полосы
        [~, idx] = sort(abs(dct_coeff(start_index:end_index)), 'descend');
        band_coeffs = zeros(size(dct_coeff(start_index:end_index)));
        band_coeffs(idx(1:num_coeff)) = dct_coeff(start_index + idx(1:num_coeff) - 1) * band_gains(band);
        dct_coeff(start_index:end_index) = band_coeffs;
    end

    % Обратное ДКП
    frame_new = idct(dct_coeff);
    
    % Синтез (схема OLA - Overlap and add) 
    rec_frame = frame_new.*w_s; 
    % схема OLA 
    output_buffer = output_buffer + rec_frame; 
    sig_out(i_beg:i_end) = output_buffer(1:h_size); 
    output_buffer = [output_buffer(h_size+1:f_size) zeros(1, h_size)]; 
end 

audiowrite('equalizer.wav', sig_out, fs);

% График
figure;
subplot (1, 2, 1)
plot(sig_in);
subplot (1, 2, 2)
plot(sig_out);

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
title('Spectrogram of Processed Signal'); 
caxis(dBRange);
colorbar;
