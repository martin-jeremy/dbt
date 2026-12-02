#!/bin/bash
# usage: DBT=<dbt binary> ADBC_LIB_DIR=<driver dir> ./fulltest.sh <container> <port>
# Resets the ft and ft_src schemas on that server, then runs the whole scenario.
C=$1; export MDB_PORT=$2
HERE=$(cd "$(dirname "$0")" && pwd)
cd "$HERE/project"; export LD_LIBRARY_PATH="${ADBC_LIB_DIR:?set ADBC_LIB_DIR to the folder holding libadbc_driver_mysql.so}${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export DYLD_LIBRARY_PATH="$ADBC_LIB_DIR${DYLD_LIBRARY_PATH:+:$DYLD_LIBRARY_PATH}"
DBT="${DBT:?set DBT to the dbt binary, e.g. ~/dbt/target/debug/dbt}"
# MDB_CLI overrides the client command, e.g. a local mariadb client on Windows.
q() { ${MDB_CLI:-docker exec $C mariadb} -uroot -prootpw -N -e "$1"; }
d() { echo "--- dbt $*"; $DBT "$@" --profiles-dir . > last.log 2>&1; echo "exit=$?"; grep -E "Failed|Error [0-9]|\] |Finished '|PASS=|ERROR=|Summary:|Processed:|WARN" last.log | grep -v "^\s*[0-9]: " | head -12; }
q "drop schema if exists ft; drop schema if exists ft_src; create schema ft_src;
create table ft_src.manual_src (id int, status varchar(20), updated_at datetime, note text);
insert into ft_src.manual_src values (1,'a','2024-01-01 00:00:00',null),(2,'a','2024-01-01 00:00:00','n2');"
echo "=== server: $(q 'select version()')"
d debug
d debug --target notls
d build
echo "counts: $(q "select concat_ws(' ', (select count(*) from ft.snap_src), (select count(*) from ft.snap_check), (select count(*) from ft.snap_newrec), (select count(*) from ft.incr_ap), (select count(*) from ft.incr_di), (select count(*) from ft.mb_events), (select count(*) from ft.customers))")"
q "update ft_src.manual_src set status='b', updated_at='2024-01-02 00:00:00' where id=1; delete from ft_src.manual_src where id=2; insert into ft_src.manual_src values (3,'a','2024-01-02 00:00:00','n3');"
d build
echo "snap_src: $(q "select group_concat(concat(id,':',status,':',ifnull(dbt_valid_to,'-')) order by id, dbt_valid_from) from ft.snap_src")"
echo "snap_check: $(q "select group_concat(concat(id,':',status,':',ifnull(dbt_valid_to,'-')) order by id, dbt_valid_from) from ft.snap_check")"
echo "snap_vtc: $(q "select group_concat(concat(id,':',status,':',dbt_valid_to) order by id, dbt_valid_from) from ft.snap_vtc")"
echo "snap_newrec: $(q "select group_concat(concat(id,':',status,':',ifnull(dbt_is_deleted,'?'),':',ifnull(dbt_valid_to,'-')) order by id, dbt_valid_from) from ft.snap_newrec")"
echo "incr_ap/incr_di/mb: $(q "select concat_ws(' | ', (select group_concat(concat(id,':',status) order by id, updated_at) from ft.incr_ap), (select group_concat(concat(id,':',status) order by id) from ft.incr_di), (select group_concat(concat(id,':',status) order by id) from ft.mb_events))")"
d build --full-refresh --exclude "resource_type:snapshot"
d run -s switchy --vars '{mat: table}'
echo "switchy type: $(q "select table_type from information_schema.tables where table_schema='ft' and table_name='switchy'")"
d run -s switchy
echo "switchy type: $(q "select table_type from information_schema.tables where table_schema='ft' and table_name='switchy'")"
d show --inline "select count(*) as n from {{ ref('customers') }}"
grep -A2 -E "^(\||│) *n *(\||│)" last.log | head -3
d compile --write-catalog
${PYTHON:-python3} -c "import json;c=json.load(open('target/catalog.json'));print('catalog nodes', len(c['nodes']), 'sources', len(c['sources']))" 2>&1
echo "fks: $(q "select group_concat(concat(table_name,':',constraint_name) order by 1) from information_schema.referential_constraints where constraint_schema='ft'")"
echo "leftovers: $(q "select group_concat(table_name) from information_schema.tables where table_schema='ft' and table_name like '%dbt%'")"
echo "m_types: $(q "select concat_ws(' ', id_str, label_s, ts_t, big_b, amount_n, ratio_f, flag_b, bad_int, dd_month, dd_day, dd_year, concat('[',sp_out,']'), sp_last) from ft.m_types where id=1")"
echo "raw_types ddl: $(q "select group_concat(concat(column_name,' ',column_type) order by ordinal_position) from information_schema.columns where table_schema='ft' and table_name='raw_types'")"
echo "tls sessions now: $(q "select variable_value from information_schema.global_status where variable_name='Ssl_accepts'")"
