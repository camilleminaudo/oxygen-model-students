# Build your own lake oxygen model

[![Binder](https://mybinder.org/badge_logo.svg)](https://mybinder.org/v2/gh/camilleminaudo/oxygen-model-students/HEAD?urlpath=rstudio)

Practical class, 2 hours. *Sistemes Dinàmics en Ecologia*, Màster en Ecologia, Gestió i Restauració del Medi Natural, Universitat de Barcelona.

You start from a tiny model of dissolved oxygen that works, and make it more realistic one process at a time.

## Start

1. Click the green **Code** button, then **Download ZIP**, and unzip the folder.
2. Double-click `oxygen-model.Rproj`.
3. Open `1_lake_model.R` and click **Source**. You should see a plot and a scoreboard.
4. Follow `worksheet.pdf`.

No RStudio on your computer? Click the **launch binder** badge above. The first launch can take several minutes. Binder forgets everything when you close it, so download your script before you leave.

No R package is needed.

## Files

| File | What it is |
| --- | --- |
| `worksheet.pdf` | Instructions, equations and hints |
| `1_lake_model.R` | The model you will develop |
| `2_numerics_lab.R` | The small pond used to compare numerical schemes |
| `helpers.R` | Plot and scoreboard functions. Nothing to edit |
| `lake_data.csv` | Lake Mendota (USA), 2009, every 30 minutes |

### Columns of `lake_data.csv`

| Column | Unit | Content |
| --- | --- | --- |
| `day` | days | Time since 18 April 2009, midnight |
| `date` | | Date and time |
| `DO_obs` | mg/L | Observed dissolved oxygen (empty = no valid measurement) |
| `temp` | °C | Water temperature at 0.5 m |
| `light` | µmol/m²/s | Photosynthetically active radiation |
| `wind` | m/s | Wind speed |

Data: North Temperate Lakes Long-Term Ecological Research programme (NTL-LTER). Gaps in temperature, light and wind were filled for this class.
