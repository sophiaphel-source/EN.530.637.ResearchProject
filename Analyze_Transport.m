function Analyze_Transport(D,out)
% Butchart (2014), doi:10.1002/2013RG000448;
% Morris et al. (2003), doi:10.1029/2002JD002614.
%
% IMPORTANT: Eulerian monthly zonal-mean v and w are NOT a Lagrangian
% parcel trajectory or the transformed Eulerian mean residual circulation.
% w is ERA5 omega (Pa/s): omega<0  =  upward motion in pressure coordinates.
% Do not interpret these plots as atmospheric residence times.

lat = D.latitude;
p = D.pressures;
months = {[12 1 2], [3 4 5], [6 7 8], [9 10 11]};
labels = {'DJF','MAM','JJA','SON'};

vars = {'u','v','w'};
titles = {'Zonal wind u (m/s)','Meridional wind v (m/s)', ...
    'Omega (Pa/s; negative upward)'};

for k = 1:3

  fig = figure('Visible','off','Color','w', ...
      'Position',[100 100 1300 700]);
  clim = D.([vars{k} '_clim']);

  if all(~isfinite(clim(:)))
      warning('%s unavailable in HDF5. Skipping.',vars{k});
      close(fig);
      continue;
  end

  for s = 1:4

    z = mean(clim(:,:,months{s}),3,'omitnan');
    subplot(2,2,s);
    contourf(lat,p,z',24,'LineColor','none');
    set(gca,'YDir','reverse','YScale','log');
    colorbar;
    xlabel('Latitude (deg)');
    ylabel('Pressure (hPa)');
    title(labels{s});

  end

  sgtitle(titles{k});
  exportgraphics(fig,fullfile(out,['Transport_' vars{k} '.png']), ...
      'Resolution',180);
  close(fig);
  
end

% Horizontal wind speed calculated at each time sample BEFORE averaging.
% sqrt(mean(u)^2+mean(v)^2) would underestimate mean wind speed.
% This is the magnitude of the zonal-mean vector, not a global average of
% local wind-speed magnitudes (longitude was discarded during processing).

U = D.u;
V = D.v;
speed = sqrt(U.^2+V.^2);

fig = figure('Visible','off','Color','w');
contourf(lat,p,mean(speed,[3 4],'omitnan')',24,'LineColor','none');
set(gca,'YDir','reverse','YScale','log');
colorbar;
xlabel('Latitude (deg)');
ylabel('Pressure (hPa)');
title('Magnitude of monthly zonal-mean horizontal wind vector (m/s)');

exportgraphics(fig,fullfile(out,'Transport_Horizontal_Wind.png'), ...
    'Resolution',180);
close(fig);

end
