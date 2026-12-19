#!/usr/bin/env bun
// schema: migrates a throwaway Postgres to the server's current schema and
// writes its tables, keys and owner views to web/src/data/schema.json.
//
//   bun main.ts [--server DIR] [--docs DIR]

import { readdirSync, readFileSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";
import { $ } from "bun";

const args = process.argv.slice(2);
const opt = (name: string, def: string) => {
  const i = args.indexOf(name);
  return i >= 0 ? args.splice(i, 2)[1] : def;
};
const here = import.meta.dir;
const server = resolve(opt("--server", `${here}/../../../server`));
const docs = resolve(opt("--docs", `${here}/../..`));
const out = `${docs}/web/src/data/schema.json`;

// The image the local stack runs, so the dump sees the same extensions.
const compose = readFileSync(`${server}/../docker-compose.yml`, "utf8");
const image = /image:\s*(paradedb\/paradedb:\S+)/.exec(compose)?.[1];
if (!image) throw new Error("no paradedb image in docker-compose.yml");

async function main() {
const name = `schema-dump-${process.pid}`;
await $`docker run -d --rm --name ${name} -e POSTGRES_PASSWORD=dump -p 127.0.0.1::5432 ${image}`.quiet();
try {
  for (let i = 0; ; i++) {
    const ok = await $`docker exec ${name} pg_isready -U postgres -h 127.0.0.1`.quiet().nothrow();
    if (ok.exitCode === 0) break;
    if (i > 60) throw new Error("postgres did not start");
    await Bun.sleep(500);
  }
  const port = (await $`docker port ${name} 5432/tcp`.text()).trim().split(":").pop();
  const url = `postgres://postgres:dump@127.0.0.1:${port}/postgres?sslmode=disable`;

  await $`go run ./cmd/migrate`.cwd(server).env({ ...process.env, DATABASE_URL: url }).quiet();
  // Contracts too: the docs show the schema once every old build has gone.
  const contracts = readdirSync(`${server}/migrations/contract`).filter((f) => f.endsWith(".sql")).sort();
  for (const f of contracts) {
    const sql = readFileSync(`${server}/migrations/contract/${f}`, "utf8");
    const tx = sql.startsWith("-- migrate: no-transaction") ? [] : ["-1"];
    await $`docker exec -i ${name} psql -U postgres -v ON_ERROR_STOP=1 -q ${tx} < ${new Response(sql)}`.quiet();
  }

  const json = await $`docker exec -i ${name} psql -U postgres -At < ${new Response(QUERY)}`.text();
  const data = JSON.parse(json);
  writeFileSync(out, `${JSON.stringify(data, null, 2)}\n`);
  const n = data.schemas.reduce((s: number, x: { tables: unknown[] }) => s + x.tables.length, 0);
  console.log(`wrote ${out.replace(`${docs}/`, "docs/")}: ${data.schemas.length} schemas, ${n} tables`);
} finally {
  await $`docker rm -f ${name}`.quiet().nothrow();
}
}

// One JSON document: schemas → tables (columns, keys, checks, indexes) and views.
const QUERY = String.raw`
WITH rel AS (
  -- Tables an extension owns (pg_cron's jobs, pg_ivm's catalog) are not ours.
  SELECT c.oid, c.relname, c.relkind, n.nspname
  FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
  WHERE c.relkind IN ('r', 'p', 'v') AND NOT c.relispartition
    AND n.nspname NOT IN ('public', 'information_schema') AND n.nspname NOT LIKE 'pg\_%'
    AND NOT EXISTS (SELECT 1 FROM pg_depend d WHERE d.classid = 'pg_class'::regclass AND d.objid = c.oid AND d.deptype = 'e')
    AND NOT EXISTS (SELECT 1 FROM pg_extension e WHERE e.extnamespace = n.oid)
),
sch AS (
  SELECT n.oid, n.nspname FROM pg_namespace n WHERE n.nspname IN (SELECT nspname FROM rel)
),
col AS (
  SELECT a.attrelid, json_agg(json_build_object(
      'name', a.attname,
      'type', format_type(a.atttypid, a.atttypmod),
      'nullable', NOT a.attnotnull,
      'default', pg_get_expr(d.adbin, d.adrelid),
      'pk', COALESCE(a.attnum = ANY (pk.conkey), false),
      'unique', EXISTS (SELECT 1 FROM pg_constraint u WHERE u.conrelid = a.attrelid AND u.contype = 'u' AND u.conkey = ARRAY[a.attnum]),
      'comment', col_description(a.attrelid, a.attnum)
    ) ORDER BY a.attnum) AS cols
  FROM pg_attribute a
  JOIN rel r ON r.oid = a.attrelid
  LEFT JOIN pg_attrdef d ON d.adrelid = a.attrelid AND d.adnum = a.attnum
  LEFT JOIN pg_constraint pk ON pk.conrelid = a.attrelid AND pk.contype = 'p'
  WHERE a.attnum > 0 AND NOT a.attisdropped
  GROUP BY a.attrelid
),
fk AS (
  SELECT c.conrelid, json_agg(json_build_object(
      'name', c.conname,
      'columns', (SELECT json_agg(a.attname ORDER BY k.i) FROM unnest(c.conkey) WITH ORDINALITY k(n, i) JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = k.n),
      'ref', fn.nspname || '.' || f.relname,
      'refColumns', (SELECT json_agg(a.attname ORDER BY k.i) FROM unnest(c.confkey) WITH ORDINALITY k(n, i) JOIN pg_attribute a ON a.attrelid = c.confrelid AND a.attnum = k.n),
      'onDelete', CASE c.confdeltype WHEN 'c' THEN 'cascade' WHEN 'n' THEN 'set null' WHEN 'd' THEN 'set default' WHEN 'r' THEN 'restrict' ELSE 'no action' END
    ) ORDER BY c.conname) AS fks
  FROM pg_constraint c
  JOIN pg_class f ON f.oid = c.confrelid
  JOIN pg_namespace fn ON fn.oid = f.relnamespace
  WHERE c.contype = 'f'
  GROUP BY c.conrelid
),
chk AS (
  SELECT conrelid, json_agg(json_build_object('name', conname, 'def', pg_get_constraintdef(oid)) ORDER BY conname) AS checks
  FROM pg_constraint WHERE contype IN ('c', 'u', 'x') AND NOT (contype = 'u' AND array_length(conkey, 1) = 1)
  GROUP BY conrelid
),
idx AS (
  SELECT i.indrelid, json_agg(json_build_object('name', ic.relname, 'def', pg_get_indexdef(i.indexrelid)) ORDER BY ic.relname) AS indexes
  FROM pg_index i JOIN pg_class ic ON ic.oid = i.indexrelid
  WHERE NOT i.indisprimary
    AND NOT EXISTS (SELECT 1 FROM pg_constraint c WHERE c.conindid = i.indexrelid)
  GROUP BY i.indrelid
),
dep AS (
  SELECT DISTINCT rw.ev_class AS view, bn.nspname || '.' || b.relname AS base
  FROM pg_rewrite rw
  JOIN pg_depend d ON d.objid = rw.oid AND d.classid = 'pg_rewrite'::regclass AND d.refclassid = 'pg_class'::regclass
  JOIN pg_class b ON b.oid = d.refobjid AND b.oid <> rw.ev_class AND b.relkind IN ('r', 'p', 'v')
  JOIN pg_namespace bn ON bn.oid = b.relnamespace
)
SELECT json_build_object('schemas', json_agg(x ORDER BY x->>'name')) FROM (
  SELECT json_build_object(
    'name', s.nspname,
    'comment', obj_description(s.oid, 'pg_namespace'),
    'tables', COALESCE((SELECT json_agg(json_build_object(
        'name', r.relname,
        'comment', obj_description(r.oid, 'pg_class'),
        'partitioned', r.relkind = 'p',
        'columns', col.cols,
        'foreignKeys', COALESCE(fk.fks, '[]'),
        'constraints', COALESCE(chk.checks, '[]'),
        'indexes', COALESCE(idx.indexes, '[]')
      ) ORDER BY r.relname)
      FROM rel r
      LEFT JOIN col ON col.attrelid = r.oid
      LEFT JOIN fk ON fk.conrelid = r.oid
      LEFT JOIN chk ON chk.conrelid = r.oid
      LEFT JOIN idx ON idx.indrelid = r.oid
      WHERE r.nspname = s.nspname AND r.relkind IN ('r', 'p')), '[]'),
    'views', COALESCE((SELECT json_agg(json_build_object(
        'name', r.relname,
        'comment', obj_description(r.oid, 'pg_class'),
        'columns', col.cols,
        'reads', COALESCE((SELECT json_agg(dep.base ORDER BY dep.base) FROM dep WHERE dep.view = r.oid), '[]')
      ) ORDER BY r.relname)
      FROM rel r LEFT JOIN col ON col.attrelid = r.oid
      WHERE r.nspname = s.nspname AND r.relkind = 'v'), '[]')
  ) AS x
  FROM sch s
) t;
`;

await main();
