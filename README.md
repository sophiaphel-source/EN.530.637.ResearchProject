# EN.530.637.ResearchProject

**HOW TO USE**
1. Download .grib file from ERA5 as follows:
- Navigate to: https://cds.climate.copernicus.eu/datasets/reanalysis-era5-pressure-levels-monthly-means?tab=download
- Monthly averages for every month, years 2021-2025, at pressure levels of 2, 3, 5, 7, 10, 20, and 30 hPa.
- Variables: temperature, specific humidity, ozone, U, V, and W velocities, as well as geopotential.
2. Ensure the data file, labeled "data.grib", is in folder ERA5_Data.
3. In MATLAB, run main.m.
4. Results appear in Results/.

**SCRIPTS**\
main.m - orchestrator\
ImportData.m - imports data, calling Python function to convert .grib file to one usable in MATLAB.\
extract_grib.py - Python script for extracting file data, using ecCodes

**FUNCTIONS**\
Build_Monthly_Climatology.m - HDF5 to zonal monthly data, with missing-data checks\
Analyze_Seasonal_Atmosphere.m - seasonal T/q/O3 plots, anomalies, T-q correlation\
Analyze_Transport.m - seasonal u/v/omega and horizontal wind vector magnitude\
Analyze_Emission_Environments.m - scenario comparison CSV (not an emissions model)

**REFERENCES**
- Butchart (2014) doi:10.1002/2013RG000448 \n
- Ingenito (2018) doi:10.1016/j.ijhydene.2018.09.208
- Kinnison et al. (2020) doi:10.1029/2020EF001626
- McPeters et al. (2007) doi:10.1029/2005JD006823
- Morris et al. (2003) doi:10.1029/2002JD002614
- Pletzer & Grewe (2024) doi:10.5194/acp-24-1743-2024
- Pletzer et al. (2022) doi:10.5194/acp-22-14323-2022
- Randel & Park (2019) doi:10.1029/2019JD030648
- Tomasi et al. (2011) doi:10.1016/j.jastp.2011.06.018
- Zhang et al. (2021) doi:10.1029/2020JD034130
