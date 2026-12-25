# Protection Monitoring Publication Tables, Synthetic Demo

This repository builds a set of report tables from protection monitoring records, in base R. Each record is one entry logged by a monitor: a concern, the people affected, the risk level, any referral and the response status. All records are fictional.

## Output

`build-tables.R` writes seven tables as CSV files and as one Markdown report:

1. monitoring coverage;
2. key indicators (people affected, disability involvement, referrals, high-risk cases, resolution);
3. types of protection concern;
4. people affected by sex and age group;
5. risk level against response status;
6. referrals by service;
7. a summary by location.

It also draws two figures, concern types and records by week. Only records marked as counting towards indicators enter the tables, which mirrors the way monitoring teams separate reportable cases from general observations.

## How to run

Base R only (R 4.1 or later). From this folder:

```
Rscript build-tables.R
```

The script writes the synthetic input to `data/` on the first run, with a fixed seed, and results go to `outputs/`.

## Data protection

Real protection data are sensitive. A production version should run on a secured machine, report small cells with care and never publish record-level data. This demo holds no personal information.

## Licence and citation

Released under the MIT License. Citation details are in `CITATION.cff`.
