#!/bin/sh
set -eu
pg_isready -q -U postgres -d postgres
