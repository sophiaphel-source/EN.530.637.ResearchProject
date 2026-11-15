function Analyze_Emission_Environments(D,out)
% Pletzer & Grewe (2024), doi:10.5194/acp-24-1743-2024;
% Pletzer et al. (2022), doi:10.5194/acp-22-14323-2022;
% Kinnison et al. (2020), doi:10.1029/2020EF001626;
% Ingenito (2018), doi:10.1016/j.ijhydene.2018.09.208;
% Zhang et al. (2021), doi:10.1029/2020JD034130.
%
% THESE ARE BACKGROUND ENVIRONMENT COMPARISONS, NOT EMISSION IMPACTS.
% Altitudes below are approximate standard-atmosphere reference values,
% NOT computed from the papers and NOT actual ERA5 geopotential height.
% Choose actual pressure levels to avoid false altitude precision.

lat = [0 30 -30 60 -60];
p = [3 5 7 10 20 30];

months = {[12 1 2], [3 4 5], [6 7 8], [9 10 11]};
labels = {'DJF','MAM','JJA','SON'};

rows = cell(numel(lat)*numel(p)*4,10); idx = 0;

for li = 1:numel(lat)
 for pi = 1:numel(p)

  [~,il] = min(abs(D.latitude-lat(li)));
  [~,ip] = min(abs(D.pressures-p(pi)));

  for s = 1:4

    idx = idx+1; mm = months{s};
    values = nan(1,6); names = {'t','q','o3','u','v','w'};

    for k = 1:6
      C = D.([names{k} '_clim']);
      values(k) = mean(reshape(C(il,ip,mm),[],1),'omitnan');
    end

    rows(idx,:) = {D.latitude(il),D.pressures(ip),labels{s}, ...
      values(1),values(2),values(3),values(4),values(5),values(6), ...
      hypot(values(4),values(5))};

  end
 end
end

T = cell2table(rows,'VariableNames',{'Latitude_deg','Pressure_hPa', ...
    'Season', 'Temperature_K','Humidity_kgkg','Ozone_kgkg','U_ms', ...
    'V_ms','Omega_Pas','HorizontalVector_ms'});

writetable(T,fullfile(out,'Hypothetical_Emission_Environments.csv'));

% Compare identical release environments; no emissions mass is specified.
% Future chemistry or trajectory simulations must use additional inputs.

end
