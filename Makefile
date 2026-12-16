.PHONY: test ingest build check all dbt-build dbt-test

# Unit tests run on a 10-row fixture and need no downloaded data.
test:
	python3 -m unittest discover -s tests -t . -v

# CSV to Parquet, then register the raw view.
ingest:
	python3 -m lakehouse.runner ingest

# Materialise staging, fact and mart models in dependency order.
build:
	python3 -m lakehouse.runner build

# Run the SQL data tests against the built warehouse.
check:
	python3 -m lakehouse.runner test

# Local dbt profile, created from the tracked example when missing.
profiles.yml:
	cp profiles.yml.example $@

# dbt workflow using the local DuckDB profile.
dbt-build: profiles.yml
	.venv/bin/dbt build --profiles-dir .

dbt-test: profiles.yml
	.venv/bin/dbt test --profiles-dir .

all: ingest build check

