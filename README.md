# accounting-data-platform

Audit analytics on a general ledger, built with dbt. The project runs journal entry
tests (JETs) over every posting, the kind of checks auditors use to find entries
worth a closer look: unusually large amounts, round numbers, odd timing, unexpected
users. The end goal is a risk ranking that combines these tests and puts the most
suspicious entries at the top.

The data is a public synthetic ledger with labeled anomalies, so every test can be
measured against what's actually wrong. It runs locally on DuckDB and Parquet, and
the same dbt models will move to AWS Athena.

## Objectives

- **Validate the ledger:** check that every journal entry balances, that the trial
   balance ties out, and that posting dates fall in the right fiscal periods
- **Assess data quality:** profile completeness, consistency and referential
   integrity across postings, accounts and documents
- **Model the general ledger:** build tested dbt layers from raw postings to
   reporting-ready marts
- **Support journal entry testing:** surface entries with audit risk indicators and
   compare them against the dataset's labeled anomalies
- **Stay portable:** run the same models on DuckDB locally and Athena on AWS

## Stack

| Layer          | Local now          | AWS later        |
| -------------- | ------------------ | ---------------- |
| Storage        | Parquet files      | S3               |
| Query engine   | DuckDB             | Athena           |
| Transformation | dbt (`dbt-duckdb`) | dbt (`dbt-athena`) |

## Journal entry tests (JETs)

Each JET is a dbt model in `gl/models/marts/`. Thresholds are dbt vars in
`gl/dbt_project.yml`.

| JET | Model | Grain | Flags | Why it matters |
| --- | --- | --- | --- | --- |
| 01 | `jet_01_top_entries_by_month` | Entry | 10 largest entries per posting month (ties included) | Large entries carry the most impact of a potential material misstatement |
| 02 | `jet_02_round_amounts__entries` | Entry | Entry totals that are a multiple of 100, from 1,000 up | Round totals often mean a manual entry or an estimate |
| 02 | `jet_02_round_amounts__lines` | Line | Line amounts that are a multiple of 100, from 100 up | Catches round net amounts hidden by tax in the entry total |
| 03 | `jet_03_whole_amounts__lines` | Line | Line amounts with no cents, from 1,000 up | Calculated amounts usually have cents, typed-in ones or estimates may not |
| 04 | `jet_04_rare_account_users` | Line | Postings to an account that makes up 1% or less of the user's entries | Users usually stick to the accounts their role covers |

## Getting started

Requires [uv](https://docs.astral.sh/uv/), Python 3.12+ and `make`.

```bash
# Clone the repo
git clone <this repo> && cd accounting-data-platform

# Install Python, dbt and DuckDB into .venv
uv sync

# Download the dataset from Zenodo into data/landing/
make data

# Convert the CSV to typed Parquet in data/raw/
make raw

# Build all dbt models and run every test
make dbt-build

# Browse model docs and lineage at http://localhost:8080
make dbt-docs
```

Other targets: `make dbt-run` (models only, no tests) and `make dbt-test` (tests
only, on models that are already built).

Results land in `data/warehouse.duckdb`. Open it with any DuckDB client, e.g.:

```sql
select * from main.jet_01_top_entries_by_month order by posting_month, amount_rank;
```

If a dbt command fails with a lock error, close any other connection to
`warehouse.duckdb` first. DuckDB allows only one process to write to the file.

## Data

This project uses the **DIB General Ledger Data** dataset: two fiscal years of
synthetic general ledger postings for a fictional company. Every entry follows
double-entry bookkeeping, and the dataset includes labeled problematic entries for
journal entry testing (audit analytics).

All credit for the dataset and the method used to generate it goes to its authors:

> Gronewald, J., Stephan, S., Rombach, A., & Fettke, P. (2026).
> *Generating synthetic journal entries for audit analytics: Method and dataset.*
> Data in Brief. https://www.sciencedirect.com/science/article/pii/S2352340926008048

> Gronewald, J., Stephan, S., Rombach, A., & Fettke, P. (2026).
> *DIB General Ledger Data* [Data set]. Zenodo.
> https://doi.org/10.5281/zenodo.22014653

The authors are with the German Research Center for Artificial Intelligence (DFKI),
Saarbrücken, Germany.

The dataset is licensed under
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The data isn't stored in
this repo; run `make data` to download the original files from Zenodo into `data/landing/`, then `make raw` to build the Parquet copy in `data/raw/`. Any converted copies (e.g. Parquet) or derived models in this
repo are changes made by this project, not by the original authors.

## Status

Local pipeline and the first three JETs are built and tested.

## Where this is going

- More JETs: timing, users, account combinations, rare accounts, duplicates
- A risk ranking that combines the JETs, scored against the labeled anomalies
- CI with GitHub Actions, then Athena on AWS
- Continuous monitoring: replay the ledger month by month with Airflow
- An autoencoder for anomaly detection, compared with the rule-based JETs
- A Bedrock agent that researches flagged entries with tools, to support or
  challenge the risk ranking

## License

Code in this repo is licensed under the [MIT License](LICENSE). The dataset is not
covered by it and keeps its own CC BY 4.0 license (see [Data](#data)).
