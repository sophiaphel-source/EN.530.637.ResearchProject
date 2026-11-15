function Analyze_Seasonal_Atmosphere(D,out)
% McPeters et al. (2007), doi:10.1029/2005JD006823;
% Tomasi et al. (2011), doi:10.1016/j.jastp.2011.06.018;
% Randel & Park (2019), doi:10.1029/2019JD030648;
% Kinnison et al. (2020), doi:10.1029/2020EF001626.
%
% Correlation is descriptive, =/= causation. Not a chemical model.

lat = D.latitude;
p = D.pressures;
months = {[12 1 2], [3 4 5], [6 7 8], [9 10 11]};
labels = {'DJF','MAM','JJA','SON'};

vars = {'t','q','o3'};
titles = {'Temperature (K)', 'Specific humidity (kg/kg)', ...
    'Ozone mass mixing ratio (kg/kg)'};

for fi = 1:3
    A = D.(vars{fi}); clim = D.([vars{fi} '_clim']);
    fig = figure('Visible','off','Color','w', ...
        'Position', [100 100 1300 700]);

    for s = 1:4
        z = mean(clim(:,:,months{s}),3,'omitnan');

        subplot(2,2,s);
        contourf(lat,p,z',20,'LineColor','none');
        set(gca,'YDir','reverse','YScale','log');
        colorbar;
        xlabel('Latitude (deg)');
        ylabel('Pressure (hPa)');
        title(labels{s});

    end

    sgtitle(['2021-2025 seasonal background: ' titles{fi}]);
    exportgraphics(fig,fullfile(out,['Seasonal_' vars{fi} '.png']), ...
        'Resolution',180);
    close(fig);

    % Calendar-month anomalies (each year - same-month multi-year mean)
    anomalies = A-clim;
    save(fullfile(out,['Anomalies_' vars{fi} '.mat']),'anomalies');

end

% Correlation of TEMP and humidity across year-month samples at each grid
% cell. Pairwise finite values, at least 8 months required. Strong 
% seasonality can dominate pooled correlations: calculate de-seasonalized 
% anomalies instead.

T = D.t - D.t_clim;
Q = D.q - D.q_clim;
R = nan(numel(lat),numel(p));
N = zeros(size(R));

for i = 1:numel(lat)

    for j = 1:numel(p)

        x = reshape(T(i,j,:,:),[],1);
        y = reshape(Q(i,j,:,:),[],1);

        good = isfinite(x)&isfinite(y);
        N(i,j) = nnz(good);

        if N(i,j) < 8 || std(x(good)) == 0 || std(y(good)) == 0
            continue; 
        end

        c = corrcoef(x(good),y(good));
        R(i,j) = c(1,2);

    end
end

fig = figure('Visible','off','Color','w');
contourf(lat,p,R',-1:0.1:1,'LineColor','none');
set(gca, 'YDir', 'reverse', 'YScale', 'log');
caxis([-1 1]);
% clim([-1 1]) % clim is supposedly better than caxis but it kept throwing me an error so idk
colorbar;
xlabel('Latitude (deg)');
ylabel('Pressure (hPa)');
title('Temperature vs humidity anomaly correlation (2021-2025)');
exportgraphics(fig,fullfile(out,'Temperature_Humidity_Correlation.png'), ...
    'Resolution',180);
close(fig);

save(fullfile(out,'Temperature_Humidity_Correlation.mat'), ...
    'R','N','lat','p');

end
