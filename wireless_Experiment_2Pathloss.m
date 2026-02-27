%% Two-Ray Model with Directional Antennas
% Parameters
f = 900e6;          % Frequency in Hz (900 MHz)
c = 3e8;            % Speed of light (m/s)
lambda = c / f;     % Wavelength (m)
R = -1;             % Ground reflection coefficient
ht = 50;            % Transmitter height (m)
hr = 2;             % Receiver height (m)
Gl = 1;             % Transmitter (LOS) antenna gain (linear)

% Gr values (linear): 1, 0.316, 0.1, 0.01 => 0, -5, -10, -20 dB
Gr_vals    = [1, 0.316, 0.1, 0.01];
Gr_dB_vals = [0, -5, -10, -20];

% Distance vector: 1m to 100,000m (log-spaced)
d = logspace(0, 5, 10000);   % 1 to 1e5

% Critical distance
dc = 4 * ht * hr / lambda;

% Piecewise linear model (slopes 0, 2, 4 on log-log dB plot)
% Anchored at d=1 (0 dB after normalization)
% Segment 1: d <= ht  => flat (slope 0)
% Segment 2: ht < d <= dc => slope 2 => -20*log10(d/ht)
% Segment 3: d > dc       => slope 4 => -20*log10(dc/ht) - 40*log10(d/dc)

PL_piece = zeros(size(d));
for i = 1:length(d)
    if d(i) <= ht
        PL_piece(i) = 0;
    elseif d(i) <= dc
        PL_piece(i) = -20*log10(d(i)/ht);
    else
        PL_piece(i) = -20*log10(dc/ht) - 40*log10(d(i)/dc);
    end
end

%% Plot: one subplot per Gr value
figure('Position', [100 100 1400 900]);

for k = 1:4
    Gr = Gr_vals(k);

    % Two-ray received power (Friis + ground reflection)
    % P_r / P_t = Gl * Gr * |E_LOS + E_ground|^2
    % Using the standard two-ray formula:
    % E_LOS      = (lambda/(4*pi)) * (1/d_LOS)  * exp(-j*2*pi*d_LOS/lambda)
    % E_reflected = (lambda/(4*pi)) * R * (1/d_ref) * exp(-j*2*pi*d_ref/lambda)
    %
    % Path lengths:
    %   d_LOS = sqrt(d^2 + (ht-hr)^2)  ≈ d for large d
    %   d_ref = sqrt(d^2 + (ht+hr)^2)

    d_LOS = sqrt(d.^2 + (ht - hr)^2);
    d_ref = sqrt(d.^2 + (ht + hr)^2);

    E_LOS  = (lambda ./ (4*pi*d_LOS)) .* exp(-1j*2*pi*d_LOS/lambda);
    E_ref  = (lambda ./ (4*pi*d_ref)) .* R .* exp(-1j*2*pi*d_ref/lambda);

    % Total received power (normalized by transmit power, antennas included)
    Pr = Gl * abs(E_LOS +  (sqrt(Gr) * E_ref)).^2;

    % Convert to dB
    Pr_dB = 10*log10(Pr);

    % Normalize so that the curve starts at 0 dB at d=1m
    Pr_dB = Pr_dB - Pr_dB(1);

    % Also normalize piecewise model to 0 dB at d=1m (already 0 at d(1))
    % PL_piece is already 0 at d<=ht, and d(1)=1<=ht=50, so it's fine.

    subplot(2, 2, k);
    semilogx(d, Pr_dB, 'b', 'LineWidth', 1.5);
    hold on;
    semilogx(d, PL_piece, 'r--', 'LineWidth', 1.5);
    xline(dc, 'k-', 'd_c', 'LabelVerticalAlignment','bottom', 'LineWidth', 1.2);

    xlabel('Distance d (m)');
    ylabel('Normalized Power (dB)');
    title(sprintf('Two-Ray Model: G_r = %g dB', Gr_dB_vals(k)));
    legend('Two-Ray Model', 'Piecewise Linear', 'Location', 'southwest');
    grid on;
    xlim([1, 1e5]);
    ylim([-120, 10]);
end

sgtitle(sprintf('Two-Ray Model: f=900MHz, h_t=50m, h_r=2m, d_c=%.1fm', dc));