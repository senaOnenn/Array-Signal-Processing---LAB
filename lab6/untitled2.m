% MATLAB Kodu (Task 5: 8x12 URA için UV Plotu - KESİN ÇÖZÜM)
% Hata düzeltmesi: pattern fonksiyonuna açıları tek bir 2xN matrisi olarak verilir.

%% 1) Array tanımı
Array = phased.URA('Size',[8 12], 'Lattice','Rectangular','ArrayNormal','x');
Array.ElementSpacing = [0.5 0.5]; % lambda/2 aralık
Array.Taper = ones(8,12); % Uniform Taper
Elem = phased.IsotropicAntennaElement('FrequencyRange',[0 3e8]);
Array.Element = Elem;
Freq = 300e6; % Çalışma frekansı
w = ones(getNumElements(Array),1); 

%% 2) Açı gridini oluştur
az = -90:1:90;   % Azimuth (yatay)
el = -90:1:90;   % Elevation (dikey)
[AZ, EL] = meshgrid(az, el);

%% 3) UV koordinatlarını hesapla (azel2uv kullanımı)
% Azimuth ve Elevation açılarını azel2uv için 2xN düzleştirilmiş matris formatına dönüştür
AzEl_flat = [AZ(:)'; EL(:)']; % <--- Bu format, pattern fonksiyonu için KRİTİKTİR!

% UV koordinatlarını hesapla
UV = azel2uv(AzEl_flat);

% U ve V koordinatlarını tekrar ızgara (grid) formatına dönüştürme
U = reshape(UV(1,:), size(AZ)); % U = cos(el)sin(az)
V = reshape(UV(2,:), size(EL)); % V = sin(el)

%% 4) Power hesapla (Hata Düzeltme Uygulandı)
% pattern fonksiyonuna yalnızca AzEl_flat matrisi verilir.
P_flat = pattern(Array, Freq, AzEl_flat, ... 
    'Type','PowerDB', 'weights', w);

% Güç verisini tekrar grid formatına dönüştürme
Pgrid = reshape(P_flat, size(AZ));

%% 5) 3D UV plot (Surf ile Çizim)
figure;
h = surf(U, V, Pgrid, 'EdgeColor','none'); 

% Görsel Ayarlar
max_dB = 0; 
min_dB = -40; 
caxis([min_dB, max_dB]); % Renk skalasını yan lobları gösterecek şekilde ayarla

xlabel('U Koordinatı (\cos(\theta)\sin(\phi))'); 
ylabel('V Koordinatı (\sin(\theta))'); 
zlabel('Yönelirlik (Power dB)');
title('Task 5: 8x12 URA - UV Düzleminde Asimetrik Hüzme');

colormap jet; 
colorbar('Label', 'Normalleştirilmiş Güç (dB)');

xlim([-1 1]); % UV uzayının teorik sınırları
ylim([-1 1]);

view(45, 60); % 3D görünüm
grid on;

camlight right;
lighting phong;