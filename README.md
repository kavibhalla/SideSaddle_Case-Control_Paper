# SideSaddle_Case-Control_Paper

This repository contains the data and analysis code accompanying the paper:

**Riding side-saddle: women pillion riders and the risk of falling from motorcycles in India, a case-control study**

Shengnan Zhang<sup>1</sup>, Rahul Goel<sup>2</sup>, Brice Batomen<sup>3</sup>, and Kavi Bhalla<sup>1</sup>

<sup>1</sup> Public Health Sciences, University of Chicago, Chicago, IL, USA  
<sup>2</sup> Transportation Research and Injury Prevention Center, Indian Institute of Technology Delhi, India  
<sup>3</sup> Dalla Lana School of Public Health, University of Toronto, Canada

**Corresponding author:** Kavi Bhalla, PhD, Public Health Sciences, University of Chicago, 5841 S. Maryland Ave., Rm. W-256, MC2000, Chicago, IL 60637, USA. Email: kavibhalla@gmail.com

## Contents

- `SideSaddle_for_R.csv`: one row per case or control entry (110 rows, 55 matched case-control pairs), with the variables relevant for analysis listed below. Cases were drawn from Police First Information Reports in Maharashtra, India, 2019-2022. The full crash database is available from https://sites.google.com/view/roadcrashesindia/home
- `CaseControlSideSaddleStudy.R`: R script that reproduces the analyses and results reported in the paper using the CSV file above. It estimates the odds ratio for women versus men using conditional logistic regression and Firth-penalized conditional logistic regression, for Model 1 (all pairs) and Model 2 (daytime pairs only).

## Data dictionary

| Variable | Description |
|----------|-------------|
| victim_id | Identifier of the matched pair; a case and its matched control share the same value |
| time      | Time of day of the matched crash (Day time or Night time) |
| Case      | Indicates whether the entry is a case or a control |
| sex       | Gender of the pillion rider (Male or Female), as recorded in the police report (cases) or coded from visible appearance in Google Street View imagery (controls) |

## How to reproduce the analysis

1. Download both files into the same folder.
2. Open `CaseControlSideSaddle.R` in R or RStudio and set the working directory to that folder.
3. Install the required packages once, if needed: `install.packages("coxphf")`. The `survival` package is included with R.
4. Run the script. The analyses were conducted in R version 4.2.3.

## License

[Data: CC BY 4.0. Code: MIT.] See the LICENSE file.
