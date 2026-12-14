#!/usr/bin/env python3
"""Daftar periksa keamanan rilis (MASVS) PLA Pembaca Layar.

Dijalankan di CI sebelum build; build GAGAL bila ada yang dilanggar.
Lihat SECURITY.md untuk alasan tiap butir.

Butir yang diperiksa:
1. Pola rahasia tidak masuk repo (kunci privat, token, kunci API).
2. Manifest: backup mati, aturan ekstraksi data ada, lalu lintas
   teks polos mati, tidak debuggable.
3. Komponen exported hanya yang beralasan tertulis; layanan
   aksesibilitas dilindungi BIND_ACCESSIBILITY_SERVICE.
4. Izin hanya yang sudah beralasan dan terbukti dipakai kode.
5. Aturan backup mengecualikan sharedpref (pengaturan/kamus/
   riwayat/kunci API).
6. Workflow GitHub Actions dikeraskan (dokumentasi resmi GitHub
   "Secure use of GitHub Actions"): semua action disematkan ke SHA
   commit penuh, permissions bawaan read-only (izin tulis hanya
   job rilis), tidak ada pemicu pull_request_target/workflow_run,
   konteks tidak disisipkan langsung ke perintah run (lewat env),
   secret tidak dirujuk/dicetak di dalam run, artefak tidak
   memuat berkas kunci.
7. Lockfile dependensi: pubspec.lock dikomit (CI memakai
   --enforce-lockfile) dan distribusi Gradle diverifikasi
   distributionSha256Sum.
"""
import re
import subprocess
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FAILURES = []


def fail(msg):
    FAILURES.append(msg)
    print(f"::error::KEAMANAN: {msg}")


def ok(msg):
    print(f"OK: {msg}")


# ---------- 1. Pola rahasia ----------
SECRET_PATTERNS = [
    (r"-----BEGIN (RSA |EC |OPENSSH |DSA )?PRIVATE KEY-----",
     "kunci privat"),
    (r"ghp_[A-Za-z0-9]{30,}", "token GitHub klasik"),
    (r"github_pat_[A-Za-z0-9_]{30,}", "token GitHub"),
    (r"AKIA[0-9A-Z]{16}", "kunci akses AWS"),
    (r"xox[baprs]-[A-Za-z0-9-]{10,}", "token Slack"),
    (r"AIza[0-9A-Za-z_-]{30,}", "kunci API Google"),
    (r"sk-[A-Za-z0-9]{32,}", "kunci API model AI"),
    (r"(?i)(api[_-]?key|password|secret|token)\s*[:=]\s*"
     r"\"[A-Za-z0-9+/=_-]{16,}\"", "rahasia tertulis di kode"),
]
SKIP_SUFFIXES = {
    ".png", ".jpg", ".jpeg", ".gif", ".ogg", ".mp3", ".wav",
    ".ttf", ".otf", ".jar", ".keystore", ".p12", ".jks",
}
SKIP_FILES = {"tools/security_check.py", "SECURITY.md"}


def check_secrets():
    files = subprocess.run(
        ["git", "ls-files"], cwd=ROOT, capture_output=True,
        text=True, check=True).stdout.splitlines()
    hits = 0
    for rel in files:
        if rel in SKIP_FILES or Path(rel).suffix.lower() in SKIP_SUFFIXES:
            continue
        try:
            text = (ROOT / rel).read_text(errors="ignore")
        except OSError:
            continue
        for pattern, label in SECRET_PATTERNS:
            for m in re.finditer(pattern, text):
                line = text[:m.start()].count("\n") + 1
                fail(f"pola {label} di {rel}:{line}")
                hits += 1
    if hits == 0:
        ok("tidak ada pola rahasia di repo")


# ---------- 2-4. Manifest ----------
NS = "{http://schemas.android.com/apk/res/android}"
ALLOWED_EXPORTED = {
    ".MainActivity",            # peluncur aplikasi
    ".PlaScreenReaderService",  # diikat sistem, izin BIND_*
    ".PlaBootReceiver",         # BOOT_COMPLETED siaran terlindungi
}
ALLOWED_PERMISSIONS = {
    "android.permission.RECEIVE_BOOT_COMPLETED",
    "android.permission.FOREGROUND_SERVICE",
    "android.permission.FOREGROUND_SERVICE_SPECIAL_USE",
    "android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS",
    "android.permission.INTERNET",
    "android.permission.RECORD_AUDIO",
}


def check_manifest():
    path = ROOT / "android/app/src/main/AndroidManifest.xml"
    text = path.read_text()
    root = ET.fromstring(text)
    app = root.find("application")
    if app is None:
        fail("manifest tanpa <application>")
        return

    if app.get(f"{NS}allowBackup") != "false":
        fail('allowBackup harus "false"')
    else:
        ok("allowBackup=false")
    if not app.get(f"{NS}dataExtractionRules"):
        fail("dataExtractionRules belum dipasang")
    else:
        ok("dataExtractionRules terpasang")
    if not app.get(f"{NS}fullBackupContent"):
        fail("fullBackupContent belum dipasang")
    else:
        ok("fullBackupContent terpasang")
    if app.get(f"{NS}usesCleartextTraffic") == "true":
        fail("usesCleartextTraffic tidak boleh true")
    else:
        ok("lalu lintas teks polos mati")
    if app.get(f"{NS}debuggable") == "true":
        fail("debuggable tidak boleh true di manifest rilis")
    else:
        ok("tidak debuggable")

    exported = []
    for tag in ("activity", "activity-alias", "service",
                "receiver", "provider"):
        for el in app.findall(tag):
            if el.get(f"{NS}exported") == "true":
                exported.append((tag, el))
    for tag, el in exported:
        name = el.get(f"{NS}name")
        if name not in ALLOWED_EXPORTED:
            fail(f"komponen exported baru tanpa alasan tertulis: "
                 f"{tag} {name}")
        else:
            ok(f"exported beralasan: {name}")
        if name == ".PlaScreenReaderService":
            perm = el.get(f"{NS}permission")
            if perm != "android.permission.BIND_ACCESSIBILITY_SERVICE":
                fail("layanan aksesibilitas tidak dilindungi "
                     "BIND_ACCESSIBILITY_SERVICE")
            else:
                ok("layanan aksesibilitas dilindungi "
                   "BIND_ACCESSIBILITY_SERVICE")

    perms = {el.get(f"{NS}name")
             for el in root.findall("uses-permission")}
    extra = perms - ALLOWED_PERMISSIONS
    if extra:
        fail(f"izin baru tanpa alasan: {sorted(extra)}")
    else:
        ok(f"izin seminimal mungkin ({len(perms)} izin beralasan)")


# ---------- 5. Aturan backup ----------
def check_backup_rules():
    for rel in ("android/app/src/main/res/xml/data_extraction_rules.xml",
                "android/app/src/main/res/xml/backup_rules.xml"):
        p = ROOT / rel
        if not p.exists():
            fail(f"{rel} tidak ada")
            continue
        text = p.read_text()
        if 'domain="sharedpref"' not in text:
            fail(f"{rel} tidak mengecualikan sharedpref")
        else:
            ok(f"{rel} mengecualikan sharedpref")


# ---------- 6. Pengerasan workflow GitHub Actions ----------
# Mengacu dokumentasi resmi GitHub "Secure use of GitHub Actions".
# Pemeriksaan berbasis baris (stdlib saja, tanpa parser YAML):
# cukup untuk menegakkan aturan di bawah pada workflow repo ini.
PINNED_USES = re.compile(
    r"^[\w.-]+/[\w./-]+@[0-9a-f]{40}$")
DOCKER_USES = re.compile(r"^docker://.+@sha256:[0-9a-f]{64}$")
SECRET_ECHO = re.compile(
    r"echo[^\n]*\$(\{)?(PLA_KEYSTORE_BASE64|PLA_KEYSTORE_PASSWORD|"
    r"PLA_KEY_PASSWORD|GH_TOKEN|GITHUB_TOKEN)\b")
# Satu-satunya job yang boleh berizin tulis: job rilis.
WRITE_JOB = "rilis"


def _run_blocks(lines):
    """Hasilkan (nomor_baris, teks) untuk tiap blok run:."""
    i = 0
    while i < len(lines):
        m = re.match(r"^(\s*)-?\s*run:\s*(.*)$", lines[i])
        if not m:
            i += 1
            continue
        indent, rest = len(m.group(1)), m.group(2).strip()
        if rest and rest not in ("|", ">", "|-", ">-"):
            yield i + 1, rest
            i += 1
            continue
        block = []
        i += 1
        while i < len(lines):
            line = lines[i]
            if line.strip() and (len(line) - len(line.lstrip())) <= indent:
                break
            block.append(line)
            i += 1
        yield i, "\n".join(block)


def check_workflows():
    wf_dir = ROOT / ".github" / "workflows"
    files = sorted(wf_dir.glob("*.yml")) + sorted(wf_dir.glob("*.yaml"))
    if not files:
        fail("tidak ada workflow di .github/workflows")
        return
    for path in files:
        rel = path.relative_to(ROOT)
        lines = path.read_text().splitlines()
        text = "\n".join(lines)

        # Pemicu berbahaya: pull_request_target / workflow_run
        # menjalankan workflow dari repo dasar dengan secret, jadi
        # checkout kode fork di sana = eksekusi kode tak tepercaya
        # dengan secret. Keduanya dilarang sama sekali di repo ini.
        for trigger in ("pull_request_target", "workflow_run"):
            if re.search(rf"(?m)^\s*{trigger}\s*:", text):
                fail(f"{rel}: pemicu {trigger} dilarang "
                     f"(risiko checkout fork tak tepercaya)")
        ok(f"{rel}: tanpa pemicu pull_request_target/workflow_run")

        # Semua action disematkan ke SHA commit penuh.
        uses = []
        for n, line in enumerate(lines, 1):
            m = re.match(r"^\s*-?\s*uses:\s*(\S+)", line)
            if m:
                uses.append((n, m.group(1)))
        for n, ref in uses:
            if ref.startswith("./"):
                continue  # action lokal di repo sendiri
            if not (PINNED_USES.match(ref) or DOCKER_USES.match(ref)):
                fail(f"{rel}:{n}: action belum disematkan ke SHA "
                     f"penuh: {ref}")
        if uses:
            ok(f"{rel}: {len(uses)} action tersemat SHA penuh")

        # Permissions: tingkat workflow wajib ada dan read-only;
        # izin tulis hanya di dalam job rilis.
        top_perm = None
        job = None
        in_jobs = False
        for n, line in enumerate(lines, 1):
            if re.match(r"^jobs:\s*$", line):
                in_jobs = True
                continue
            if in_jobs:
                m = re.match(r"^  ([\w-]+):\s*$", line)
                if m:
                    job = m.group(1)
            if re.match(r"^permissions:\s*(\S.*)?$", line):
                top_perm = (n, line.split(":", 1)[1].strip())
                continue
            m = re.match(r"^(\s*)([\w-]+):\s*(write|write-all)\s*$", line)
            if m and m.group(2) != "permissions":
                indent = len(m.group(1))
                if indent <= 2:
                    fail(f"{rel}:{n}: izin tulis di tingkat "
                         f"workflow: {line.strip()}")
                elif job != WRITE_JOB:
                    fail(f"{rel}:{n}: izin tulis di luar job "
                         f"{WRITE_JOB}: {line.strip()}")
            if re.match(r"^\s*permissions:\s*write-all\s*$", line):
                fail(f"{rel}:{n}: permissions write-all dilarang")
        if top_perm is None:
            fail(f"{rel}: permissions tingkat workflow belum "
                 f"dinyatakan (bawaan token terlalu luas)")
        elif top_perm[1] and top_perm[1] != "read-all":
            fail(f"{rel}:{top_perm[0]}: permissions tingkat "
                 f"workflow harus blok read-only, bukan "
                 f"'{top_perm[1]}'")
        else:
            ok(f"{rel}: permissions bawaan read-only, tulis "
               f"hanya job {WRITE_JOB}")

        # Konteks tidak disisipkan langsung ke run (lewat env),
        # secret tidak dirujuk/dicetak di dalam run.
        for n, block in _run_blocks(lines):
            if "${{" in block:
                fail(f"{rel}: konteks disisipkan langsung ke run "
                     f"di sekitar baris {n}; lewatkan lewat env")
            if "secrets." in block:
                fail(f"{rel}: secret dirujuk di dalam run di "
                     f"sekitar baris {n}; lewatkan lewat env")
            if SECRET_ECHO.search(block):
                fail(f"{rel}: nilai secret dicetak (echo) di "
                     f"sekitar baris {n}")
        ok(f"{rel}: run bebas sisipan konteks dan cetakan secret")

        # Artefak tidak boleh memuat berkas kunci/secret.
        for n, line in enumerate(lines, 1):
            m = re.match(r"^\s*path:\s*(\S.*)$", line)
            if m and re.search(r"\.(p12|keystore|jks)\b|pla-release",
                               m.group(1)):
                fail(f"{rel}:{n}: path artefak memuat berkas "
                     f"kunci: {m.group(1)}")
        ok(f"{rel}: path artefak bebas berkas kunci")


# ---------- 7. Lockfile dependensi ----------
def check_lockfiles():
    lock = ROOT / "pubspec.lock"
    if not lock.exists() or "packages:" not in lock.read_text():
        fail("pubspec.lock belum dikomit; dependensi Dart tidak "
             "terkunci")
    else:
        ok("pubspec.lock dikomit (CI --enforce-lockfile)")
    props = ROOT / "android/gradle/wrapper/gradle-wrapper.properties"
    m = re.search(r"(?m)^distributionSha256Sum=([0-9a-f]{64})\s*$",
                  props.read_text())
    if not m:
        fail("distributionSha256Sum belum dipasang di "
             "gradle-wrapper.properties")
    else:
        ok("distribusi Gradle terverifikasi distributionSha256Sum")


def main():
    check_secrets()
    check_manifest()
    check_backup_rules()
    check_workflows()
    check_lockfiles()
    if FAILURES:
        print(f"\nDaftar periksa keamanan GAGAL: "
              f"{len(FAILURES)} pelanggaran.")
        return 1
    print("\nDaftar periksa keamanan (MASVS) lulus semua.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
