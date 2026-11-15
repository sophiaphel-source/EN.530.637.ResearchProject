# Extract grib

import eccodes
import numpy as np
import h5py
import json
import sys
import os

# --------------------------------------------------
# 1. READ SETTINGS FROM MATLAB
# --------------------------------------------------

config_file = sys.argv[1]

with open(config_file, "r") as f:
    config = json.load(f)

grib_file = config["grib_file"]
output_file = config["output_file"]

years = config["years"]
months = config["months"]
pressures = config["pressures"]

print("\nGRIB extraction started")
print("Years:", years)
print("Months:", months)
print("Pressure levels:", pressures)


# --------------------------------------------------
# 2. PREPARE OUTPUT
# --------------------------------------------------

if os.path.exists(output_file):
    os.remove(output_file)

message_count = 0
matching_count = 0


# --------------------------------------------------
# 3. READ GRIB FILE ONE MESSAGE AT A TIME
# --------------------------------------------------

with open(grib_file, "rb") as grib:

    with h5py.File(output_file, "w") as output:

        while True:

            gid = eccodes.codes_grib_new_from_file(grib)

            if gid is None:
                break

            try:

                # Read metadata before extracting values
                date = eccodes.codes_get(gid, "dataDate")
                month = date % 10000 // 100
                year = date // 10000

                level = eccodes.codes_get(gid, "level")

                level_type = eccodes.codes_get(
                    gid, "typeOfLevel"
                )

                variable = eccodes.codes_get(
                    gid, "shortName"
                )

                time = eccodes.codes_get(
                    gid, "dataTime"
                )

                message_count += 1

                # Check selection criteria
                if (
                    year not in years
                    or month not in months
                    or level not in pressures
                    or level_type != "isobaricInhPa"
                ):
                    continue

                print(
                    f"Extracting {date} | "
                    f"{time:04d} | "
                    f"{level} hPa | "
                    f"{variable}"
                )

                # Extract only the selected message's values
                values = eccodes.codes_get_array(
                    gid, "values"
                )

                # Grid dimensions
                Ni = eccodes.codes_get(gid, "Ni")
                Nj = eccodes.codes_get(gid, "Nj")

                # Organize data by date/time/pressure/variable
                group_name = (
                    f"{date}/{time:04d}/level_{level}"
                )

                group = output.require_group(group_name)

                # Avoid overwriting if multiple messages
                # have the same date/time/level/variable
                dataset_name = variable
                suffix = 1

                while dataset_name in group:
                    dataset_name = f"{variable}_{suffix}"
                    suffix += 1

                # Write numerical values to HDF5
                dataset = group.create_dataset(
                    dataset_name,
                    data=np.asarray(values),
                    compression="gzip",
                    compression_opts=1
                )

                # Store grid information
                dataset.attrs["Ni"] = Ni
                dataset.attrs["Nj"] = Nj
                dataset.attrs["date"] = date
                dataset.attrs["time"] = time
                dataset.attrs["level"] = level
                dataset.attrs["shortName"] = variable

                matching_count += 1

            finally:

                eccodes.codes_release(gid)


# --------------------------------------------------
# 4. FINISHED
# --------------------------------------------------

print("\nExtraction complete!")
print("Total GRIB messages scanned:", message_count)
print("Matching messages extracted:", matching_count)
print("Output:", output_file)