#!/bin/sh
set -eu
psql -X -w -v ON_ERROR_STOP=1 -U postgres -d postgres \
  -c 'CREATE USER analyst' \
  -c 'CREATE DATABASE superstore OWNER analyst'
psql -X -w -v ON_ERROR_STOP=1 -U analyst -d superstore <<'SQL'
CREATE TABLE public.customers (
    customer_id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    segment TEXT CONSTRAINT customers_segment_check
        CHECK (segment IN ('Consumer', 'Corporate', 'Home Office'))
);
SQL
