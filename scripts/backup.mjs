// Backup consistente do banco SQLite do Pulso (seguro com o sistema rodando).
// Uso: node scripts/backup.mjs [pastaDeBackup] [pastaExterna]
// Mantém os últimos 30 backups. Se pastaExterna for dada, copia para lá também.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { DatabaseSync } from "node:sqlite";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const dbPath = process.env.PULSO_DB_PATH || path.join(root, "data", "pulso.sqlite");
const destDir = path.resolve(process.argv[2] || path.join(root, "backups"));
const extDir = process.argv[3] ? path.resolve(process.argv[3]) : "";
const KEEP = 30;

if (!fs.existsSync(dbPath)) { console.error(`Banco não encontrado: ${dbPath}`); process.exit(1); }
fs.mkdirSync(destDir, { recursive: true });
const stamp = new Date().toISOString().replace(/[:T]/g, "-").slice(0, 19);
const out = path.join(destDir, `pulso-${stamp}.sqlite`);

const db = new DatabaseSync(dbPath);
db.exec("PRAGMA busy_timeout = 10000");
db.exec(`VACUUM INTO '${out.replace(/'/g, "''")}'`);
db.close();

// Confere que a cópia abre e está íntegra.
const chk = new DatabaseSync(out, { readOnly: true });
const ok = chk.prepare("PRAGMA integrity_check").get().integrity_check === "ok";
chk.close();
if (!ok) { fs.rmSync(out, { force: true }); console.error("Backup corrompido, descartado."); process.exit(1); }

const prune = (dir) => {
  const files = fs.readdirSync(dir).filter((f) => /^pulso-.*\.sqlite$/.test(f)).sort();
  for (const f of files.slice(0, Math.max(0, files.length - KEEP))) fs.rmSync(path.join(dir, f), { force: true });
};
prune(destDir);
if (extDir) {
  fs.mkdirSync(extDir, { recursive: true });
  fs.copyFileSync(out, path.join(extDir, path.basename(out)));
  prune(extDir);
}
console.log(`Backup OK: ${out}${extDir ? ` (cópia em ${extDir})` : ""}`);
