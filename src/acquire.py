"""Fetch sources once, record provenance. Official files placed by hand are picked up automatically."""
import hashlib, json, urllib.request, datetime as dt
from common import RAW
OECD_OFFICIAL = RAW/"oecd/OECD AI Capability Gap Index_public data.xlsx"
SOURCES = [
 ("oecd_official", OECD_OFFICIAL,
  "https://aicapabilityindicators.oecd.org/assets/data/OECD%20AI%20Capability%20Gap%20Index_public%20data.xlsx", "official"),
 ("ilo_genai_scores", RAW/"supplementary/Final_Scores_ISCO08_Gmyrek_et_al_2025.xlsx",
  "https://raw.githubusercontent.com/pgmyrek/2025_GenAI_scores_ISCO08/ce5fc25c2a0db2757c5bfa797c4cfc8b408431ea/Final_Scores_ISCO08_Gmyrek_et_al_2025.xlsx",
  "paper authors' repository, CC BY 4.0"),
]
def acquire(download=True):
    log = []
    for name, path, url, status in SOURCES:
        if not path.exists() and download:
            try:
                urllib.request.urlretrieve(url, path)
            except Exception as e:
                print(f"{name}: download failed ({e}); save it manually to {path.name}")
        rec = {"name":name, "url":url, "status":status, "available":path.exists()}
        if path.exists():
            rec |= {"file":str(path.relative_to(RAW.parents[1])), "bytes":path.stat().st_size,
                    "sha256":hashlib.sha256(path.read_bytes()).hexdigest(),
                    "obtained":dt.date.fromtimestamp(path.stat().st_mtime).isoformat()}
        log.append(rec)
    ilostat_files = sorted((RAW/"ilostat").glob("*.csv*"))
    ilostat_details = [{"file":p.name, "bytes":p.stat().st_size,
                        "sha256":hashlib.sha256(p.read_bytes()).hexdigest(),
                        "obtained":dt.date.fromtimestamp(p.stat().st_mtime).isoformat()}
                       for p in ilostat_files]
    log.append({"name":"ilostat_genai_employment","status":"official, manual download",
                "url":"https://ilostat.ilo.org/data/","available":bool(ilostat_files),"files":ilostat_details})
    (RAW/"provenance.json").write_text(json.dumps(log, indent=2))
    return log
