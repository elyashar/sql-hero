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

INSERT INTO public.customers (customer_id, name, segment) VALUES
    ('DP-13000', 'Darren Powers', 'Consumer'),
    ('PO-19195', 'Phillina Ober', 'Home Office'),
    ('MB-18085', 'Mick Brown', 'Consumer'),
    ('ME-17320', 'Maria Etezadi', 'Home Office'),
    ('JO-15145', 'Jack O''Briant', 'Corporate'),
    ('LS-17230', 'Lycoris Saunders', 'Consumer'),
    ('VS-21820', 'Vivek Sundaresam', 'Consumer'),
    ('MS-17830', 'Melanie Seite', 'Consumer'),
    ('AJ-10780', 'Anthony Jacobs', 'Corporate'),
    ('SV-20365', 'Seth Vernon', 'Consumer'),
    ('BD-11605', 'Brian Dahlen', 'Consumer'),
    ('ND-18370', 'Natalie DeCherney', 'Consumer'),
    ('MM-17920', 'Michael Moore', 'Consumer');
SQL
