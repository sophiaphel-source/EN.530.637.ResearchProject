function D = Build_Monthly_Climatology(filename,pressures,years)
% Compute zonal monthly means from the user's existing GRIB->HDF5 layout.
% Scientific motivation: McPeters et al. (2007), doi:10.1029/2005JD006823;
% Tomasi et al. (2011), doi:10.1016/j.jastp.2011.06.018.
% Algorithmic convention (not a claim from either paper): each available
% timestamp contributes equally. Missing months remain NaN, never zero.
% Units assumed from ERA5 short names: t K; q/o3 kg kg^-1;
% u/v m s^-1; w Pa s^-1 (pressure vertical velocity, NOT m s^-1).
Ni=1440; Nj=721; nP=numel(pressures); nY=numel(years);
names={'t','o3','q','u','v','w'}; nV=numel(names);
S=zeros(Nj,nP,12,nY,nV); C=zeros(Nj,nP,12,nY,nV);
info=h5info(filename);
for di=1:numel(info.Groups)
    group=info.Groups(di); token=regexp(group.Name,'(\d{8})$','tokens','once');
    if isempty(token), continue; end
    ds=token{1}; yr=str2double(ds(1:4)); mo=str2double(ds(5:6));
    yi=find(years==yr,1);
    if isempty(yi) || mo<1 || mo>12, continue; end
    fprintf('Reading %s\n',ds);
    for ti=1:numel(group.Groups)
        timePath=group.Groups(ti).Name;
        for pi=1:nP
            base=sprintf('%s/level_%d/',timePath,pressures(pi));
            for vi=1:nV
                try
                    raw=h5read(filename,[base names{vi}]);
                    if numel(raw)~=Ni*Nj, continue; end
                    % Matches Latitude_Altitude_Plots.m orientation.
                    grid=flipud(reshape(raw,[Ni,Nj])');
                    z=mean(grid,2,'omitnan');
                    ok=isfinite(z); z(~ok)=0;
                    S(:,pi,mo,yi,vi)=S(:,pi,mo,yi,vi)+z;
                    C(:,pi,mo,yi,vi)=C(:,pi,mo,yi,vi)+ok;
                catch
                    % Dataset not available for this time/level/variable.
                end
            end
        end
    end
end
A=S./max(C,1); A(C==0)=NaN;
D.latitude=linspace(-90,90,Nj)'; D.pressures=pressures(:)';
D.years=years(:)'; D.months=1:12; D.count=C;
for vi=1:nV
    D.(names{vi})=A(:,:,:,:,vi);
end
% Five-year mean of monthly means; equally weights years for each month.
for vi=1:nV
    D.([names{vi} '_clim'])=mean(D.(names{vi}),4,'omitnan');
end
fprintf('Available year-month entries for temperature: %d / %d\n', ...
    nnz(squeeze(any(any(isfinite(D.t),1),2))),12*nY);
end
