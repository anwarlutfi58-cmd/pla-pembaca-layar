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


def main():
    check_secrets()
    check_manifest()
    check_backup_rules()
    if FAILURES:
        print(f"\nDaftar periksa keamanan GAGAL: "
              f"{len(FAILURES)} pelanggaran.")
        return 1
    print("\nDaftar periksa keamanan (MASVS) lulus semua.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
