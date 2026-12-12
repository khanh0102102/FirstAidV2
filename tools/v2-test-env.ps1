# Use in a dedicated PowerShell session after starting the V2 portable stack.
. (Join-Path $PSScriptRoot 'v2-env.ps1')
if (!$env:FIRSTAID_PYTHON) {
    $env:FIRSTAID_PYTHON = Join-Path $projectRoot 'ai\.venv\Scripts\python.exe'
}
$credentials = Get-Content -LiteralPath (Join-Path $local 'credentials.json') -Raw | ConvertFrom-Json
if ($credentials.database_port -ne 55442 -or $credentials.database_name -ne 'firstaid_v2' -or
    $credentials.database_user -ne 'firstaid_v2_local') {
    throw 'Expected the dedicated V2 portable instance.'
}
$env:FIRSTAID_PG_BIN = $credentials.postgres_bin
$env:FIRSTAID_TEST_SNAPSHOTS = Join-Path $local 'publication.json'
$user = [Uri]::EscapeDataString($credentials.database_user)
$pass = [Uri]::EscapeDataString($credentials.database_password)
$env:TEST_DATABASE_URL = "postgresql://$($user):$($pass)@127.0.0.1:55442/firstaid_v2_test"
# Confirm the actual server's data directory before creating a separate test database.
@'
import os, psycopg
from psycopg.conninfo import make_conninfo
from pathlib import Path
root = Path(os.environ['FIRSTAID_TEST_SNAPSHOTS']).parent
conninfo = make_conninfo(os.environ['TEST_DATABASE_URL'], dbname='firstaid_v2')
with psycopg.connect(conninfo, autocommit=True) as conn:
    folder = Path(conn.execute('SHOW data_directory').fetchone()[0])
    if folder.resolve() != (root / 'postgres-data').resolve():
        raise SystemExit('Unexpected PostgreSQL directory')
    if not conn.execute("SELECT 1 FROM pg_database WHERE datname='firstaid_v2_test'").fetchone():
        conn.execute('CREATE DATABASE firstaid_v2_test')
'@ | & $env:FIRSTAID_PYTHON -
if ($LASTEXITCODE -ne 0) {
    Remove-Item Env:TEST_DATABASE_URL -ErrorAction SilentlyContinue
    throw 'Cannot prepare V2 tests. Start the dedicated portable database first.'
}
Remove-Variable user,pass,credentials
