close all;

tref = 0.0005;
SNR = 100;

[y, Fs] = audioread("drone.wav");

if size(y, 2) > 1
    y = mean(y, 2);
end

% Paramètres du retard
delaySeconds = 0.0005; % Durée du retard en secondes
delaySamples = round(delaySeconds * Fs); % Nombre d'échantillons

% Création du vecteur retardé
% On ajoute 'delaySamples' zéros au début du signal
yDelayed = [zeros(delaySamples, size(y,2)); y];
yDelayed = awgn(yDelayed,SNR); %On bruite
%On rallonge y
y = [y; zeros(delaySamples, size(y,2))];
y = awgn(y,SNR); %On bruite

%On corrèle 
[r,c] = xcorr(y,yDelayed);
%On cherche le retard
[valMax, idx] = max(r);
lagMax = c(idx);
t=lagMax/Fs;

disp("La diff de retard est de " + t + " secondes");
if (abs(t)>tref)
    disp("Le retard est trop grand par rapport au seuil, buit trop élevé");
else
    %On cherche l'angle
    delta = acos(t/tref)*180/pi;
    disp("Angle associé: "+delta+"°");
end


figure
tiledlayout(3, 1)
nexttile
plot(y);
title("Signal simple");

nexttile
plot(yDelayed);
title("Signal retardé");

nexttile
plot(c,r)
title("corr")

n = length(y);
Y = fft(y);

f = (0:n-1) * (Fs / n);
power = abs(Y).^2 / n;

figure
plot(f(1:floor(n/2)), power(1:floor(n/2)))


a = 800;   % fréquence basse en Hz
b = 1500;  % fréquence haute en Hz

yFiltered = bandpass(y, [a b], Fs);

% --- Spectre original ---
n = length(y);
Y = fft(y);
f = (0:n-1) * (Fs / n);
powerDb = 10 * log10((abs(Y).^2 / n) + eps);

% --- Spectre filtré ---
nFilt = length(yFiltered);
YFilt = fft(yFiltered);
fFilt = (0:nFilt-1) * (Fs / nFilt);
powerDbFilt = 10 * log10((abs(YFilt).^2 / nFilt) + eps);

figure
tiledlayout(2, 2)

nexttile
plot(f(1:floor(n/2)), powerDb(1:floor(n/2)))
xlabel("Fréquence (Hz)")
ylabel("Puissance (dB)")
title("Spectre du signal audio")
grid on

nexttile
plot(fFilt(1:floor(nFilt/2)), powerDbFilt(1:floor(nFilt/2)))
xlabel("Fréquence (Hz)")
ylabel("Puissance (dB)")
title("Spectre du signal audio filtré")
grid on

nexttile
spectrogram(y, 1024, 768, 1024, Fs, "yaxis")
title("Spectrogramme du signal audio")
grid on

nexttile
spectrogram(yFiltered, 1024, 768, 1024, Fs, "yaxis")
title("Spectrogramme du signal filtré")
grid on
xlabel("Fréquence (Hz)")
ylabel("Puissance")
title("Spectre du signal audio")
