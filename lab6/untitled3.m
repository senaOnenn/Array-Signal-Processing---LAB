%% MATLAB Code (UCA: Azimuth vs Elevation Cuts) - Error-Free
clc; clear; close all;

%% 1) Array definition
Array = phased.UCA('NumElements', 10, 'Radius', 1, 'ArrayNormal','z');
Elem = phased.IsotropicAntennaElement('FrequencyRange',[0 300e6]);
Array.Element = Elem;

Frequency = 300e6;
w = ones(getNumElements(Array),1); % Uniform weights

%% 2) Plot 2D azimuth and elevation cuts on the same figure
figure; hold on;

% Azimuth cut (elevation = 0 deg)
pattern(Array, Frequency, -180:180, 0, ...
    'PropagationSpeed', 3e8, 'CoordinateSystem','rectangular', ...
    'weights', w, 'Type','PowerDB','Normalize',true,'PlotStyle','Overlay');

% Elevation cut (azimuth = 0 deg)
pattern(Array, Frequency, 0, -90:90, ...
    'PropagationSpeed', 3e8, 'CoordinateSystem','rectangular', ...
    'weights', w, 'Type','PowerDB','Normalize',true,'PlotStyle','Overlay');

xlabel('Angle (degrees)');
ylabel('Normalized Power (dB)');
title('UCA Azimuth vs Elevation Cuts');
grid on;

% Legend: manually added since pattern() does not return plot handles
legend('Azimuth Cut (el=0)', 'Elevation Cut (az=0)');

hold off;
