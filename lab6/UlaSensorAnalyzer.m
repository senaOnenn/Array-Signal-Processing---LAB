%% UlaSensorAnalyzer_AF_Gorev9_Final.m
% Array Factor (AF) ile Görev 5, 6, 7, 8 ve GÖREV 9 çizimleri.
clear; close all; clc;

%% Ortam parametreleri
Frequency = 300e6;
c = 300e6;           % Işık hızı (Yayılım hızı)
lambda = c / Frequency; % Dalga boyu
k = 2*pi / lambda;    % Dalga sayısı

%% ---------- Yardımcı fonksiyon: Array Factor (AF) hesaplama ----------
% AF(az) = sum_n w_n * exp(1j * k * y_n * sin(az))
AF_compute = @(weights, y_positions, az_deg) ...
    ( arrayfun(@(az) sum(weights(:).' .* exp(1j * k * y_positions(:).' * sind(az))), az_deg) );

%% ---------- GÖREV 5: Tapering Testi (N=16, d=0.5 lambda) ----------
NumElements = 16;
d = 0.5 * lambda;
n = (0:NumElements-1);
y_positions = (n - (NumElements-1)/2) * d;
w_uniform = ones(NumElements,1);
w_hann = hann(NumElements);
w_hamming = hamming(NumElements);
try
    w_cheb = chebwin(NumElements,20);
catch
    w_cheb = ones(NumElements,1);
    warning('chebwin bulunamadı - chebwin yerine uniform kullanılacak.');
end
az = -180:180;
AF1 = AF_compute(w_uniform, y_positions, az);
AF2 = AF_compute(w_hann, y_positions, az);
AF3 = AF_compute(w_cheb, y_positions, az);
AF4 = AF_compute(w_hamming, y_positions, az);
P1_db = 10*log10( (abs(AF1).^2) / max(abs(AF1).^2) );
P2_db = 10*log10( (abs(AF2).^2) / max(abs(AF2).^2) );
P3_db = 10*log10( (abs(AF3).^2) / max(abs(AF3).^2) );
P4_db = 10*log10( (abs(AF4).^2) / max(abs(AF4).^2) );
figure(5); clf; hold on; grid on;
plot(az, P1_db, 'LineWidth',1.2);
plot(az, P2_db, 'LineWidth',1.2);
plot(az, P3_db, 'LineWidth',1.2);
plot(az, P4_db, 'LineWidth',1.2);
title('Task 5: Tapering Effect Comparison (AF, N=16, d=0.5\lambda)');
xlabel('Azimuth (deg)'); ylabel('Normalized Power (dB)');
legend({'Uniform','Hann','Chebyshev (20 dB)','Hamming'}, 'Location','Best');
xlim([-180 180]);
ylim([-80 5]);
hold off;

%% ---------- GÖREV 6: Aynı Açıklık Boyutu Karşılaştırması ----------
N_A = 21; dA = 0.5 * lambda; nA = 0:N_A-1; yA = (nA - (N_A-1)/2) * dA; wA = ones(N_A,1);
AFA = AF_compute(wA, yA, az);
PA_db = 10*log10( (abs(AFA).^2) / max(abs(AFA).^2) );
N_B = 10; dB = 1 * lambda; nB = 0:N_B-1; yB = (nB - (N_B-1)/2) * dB; wB = ones(N_B,1);
AFB = AF_compute(wB, yB, az);
PB_db = 10*log10( (abs(AFB).^2) / max(abs(AFB).^2) );
figure(6); clf; hold on; grid on;
plot(az, PA_db, 'LineWidth',1.2);
plot(az, PB_db, 'LineWidth',1.2);
title('Task 6: Array Comparison at Similar Aperture Size (AF)');
xlabel('Azimuth (deg)'); ylabel('Normalized Power (dB)');
legend({sprintf('A: N=%d, d=0.5\\lambda',N_A), sprintf('B: N=%d, d=1\\lambda',N_B)}, 'Location','Best');
xlim([-180 180]);
ylim([-80 5]);
hold off;

%% ---------- GÖREV 7: Window (FFT) – Taper Analogy (N Karşılaştırması) ----------
N_values = [8 16 32 64]; FFT_SIZE = 2048; legendLabel = {};
figure(100); clf; hold on; grid on;
title('Task 7: Normalized Spectrum of Rectangular Window vs. Sample Size (N)');
xlabel('Normalized Frequency (f/fs)'); ylabel('Magnitude (dB)');
for i = 1:numel(N_values)
    N_current = N_values(i);
    win = rectwin(N_current);
    fftWin = fft(win, FFT_SIZE) / sum(win); % Normalized
    fftWinBaseB = fftshift(fftWin);
    freq = linspace(-0.5, 0.5, FFT_SIZE);
    plot(freq, 20*log10(abs(fftWinBaseB)), 'LineWidth', 1.2);
    legendLabel{i} = ['N = ' num2str(N_current)];
end
legend(legendLabel, 'Location', 'Best');
xlim([-0.5 0.5]); ylim([-80 5]); hold off;

%% ---------- GÖREV 8: Window (FFT) – Taper Analogy (Pencere Şekli Karşılaştırması) ----------
N_fixed = 32; FFT_SIZE = 2048;
win_rect = rectwin(N_fixed); win_hann = hann(N_fixed); win_hamming = hamming(N_fixed);
windows = {'Rectangular', 'Hann', 'Hamming'};
weights = {win_rect, win_hann, win_hamming}; legendLabel_T8 = {};
figure(108); clf; hold on; grid on;
title(sprintf('Task 8: Window Shape Comparison for Fixed N = %d (Normalized)', N_fixed));
xlabel('Normalized Frequency (f/fs)'); ylabel('Magnitude (dB)');
for i = 1:numel(windows)
    win_current = weights{i};
    fftWin = fft(win_current, FFT_SIZE) / sum(win_current); % Normalized
    fftWinBaseB = fftshift(fftWin);
    freq = linspace(-0.5, 0.5, FFT_SIZE);
    plot(freq, 20*log10(abs(fftWinBaseB)), 'LineWidth', 1.2);
    legendLabel_T8{i} = windows{i};
end
legend(legendLabel_T8, 'Location', 'Best');
xlim([-0.5 0.5]); ylim([-160 5]); hold off;

%% ---------- GÖREV 9: Window (FFT) – Taper Analogy (Ana Lob Seviyesi ve Kayıp) ----------
% N=32 için Rectangular, Hann, Hamming ve Chebyshev (20 dB) pencerelerinin normalize edilmemiş karşılaştırması
N_fixed_T9 = 32;
FFT_SIZE_T9 = 2048;

% Pencereleri oluştur
win_rect_T9 = rectwin(N_fixed_T9);
win_hann_T9 = hann(N_fixed_T9);
win_hamming_T9 = hamming(N_fixed_T9);
try
    win_cheb_T9 = chebwin(N_fixed_T9, 20); % 20 dB SLL
catch
    win_cheb_T9 = rectwin(N_fixed_T9); % chebwin yoksa Rectangular ile devam et (ancak tabloda Rectangular değeri görünür)
    warning('chebwin bulunamadı - Chebyshev (20 dB) yerine Rectangular kullanılacak.');
end

% Pencere isimleri ve ağırlıkları
windows_T9 = {'Rectangular', 'Hann', 'Hamming', 'Chebyshev (20 dB)'};
weights_T9 = {win_rect_T9, win_hann_T9, win_hamming_T9, win_cheb_T9};
legendLabel_T9 = {};
max_level_linear = zeros(1, numel(windows_T9));
max_level_db = zeros(1, numel(windows_T9));
gain_loss_db = zeros(1, numel(windows_T9));

figure(109); clf; hold on; grid on;
title(sprintf('Task 9: Window Shape Comparison for Fixed N = %d (Unnormalized)', N_fixed_T9));
xlabel('Normalized Frequency (f/fs)');
ylabel('Magnitude (dB)');

% Rectangular'ın maksimum seviyesi (doğrusal) referans alınır
ref_max_linear = sum(win_rect_T9); % N=32
ref_max_db = 20*log10(ref_max_linear);

for i = 1:numel(windows_T9)
    win_current = weights_T9{i};
    
    % FFT hesapla (Normalize etME)
    fftWin = fft(win_current, FFT_SIZE_T9);
    
    % Ana lobun maksimum seviyesini kaydet (Lineer toplam sum(w_n) olmalıdır)
    max_level_linear(i) = max(abs(fftWin));
    max_level_db(i) = 20*log10(max_level_linear(i));
    gain_loss_db(i) = ref_max_db - max_level_db(i);

    % Frekans ekseninde sıfırı ortaya al (fftshift)
    fftWinBaseB = fftshift(fftWin);
    
    % Spektrumu çiz (20*log10 ile dB cinsinden)
    plot(freq, 20*log10(abs(fftWinBaseB)), 'LineWidth', 1.2);
    
    % Etiketi kaydet
    legendLabel_T9{i} = windows_T9{i};
end

legend(legendLabel_T9, 'Location', 'Best');
xlim([-0.5 0.5]);
% Y eksenini, tepe değerlerinin görünmesi için Rectangular'ın tepesine göre ayarla
ylim([ref_max_db-40 ref_max_db+5]);
hold off;

disp('Bitti — figure(5), figure(6), figure(100), figure(108) ve figure(109) oluşturuldu (AF/FFT temelli).');