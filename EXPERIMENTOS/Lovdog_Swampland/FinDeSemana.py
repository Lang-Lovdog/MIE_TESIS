#!/usr/bin/env python3
"""
Orquestador dinámico para Lovdog Swampland.
- 3 slots como máximo.
- Cola de prioridad leída de priority.txt (una línea: ALG DIR ID).
- Regla de mezcla: si no hay ningún GA/PSO corriendo, se prefiere un GA/PSO;
  si no hay ningún ASO/VCS, se prefiere un ASO/VCS.
- Detección de terminación por pgrep sobre LovdogSwamplandMain4.py.
- Se detiene cuando cada algoritmo alcanza TARGET (16) o al agotar la cola.

Uso:
    python orchestrator.py --status            # progreso por algoritmo
    python orchestrator.py --dry-run --once    # simula 1 pasada
    python orchestrator.py --dry-run           # simula toda la cola
    python orchestrator.py --once              # lanza 1 pasada real
    python orchestrator.py                     # modo continuo (lo que dejas)
    python orchestrator.py --reset             # limpia estado y empieza de cero
"""

import argparse
import logging
import re
import subprocess
import sys
import time
from pathlib import Path
import os

# ------------------------------------------------------------------ config
BASE = Path.cwd()
RUNNER      = "./RunLibre-RS.sh"
PRIORITY_F  = Path("priority.txt")
LOG_FILE    = Path("orchestrator.log")

ITER        = 89
MAX_SLOTS   = int(os.cpu_count()/int(os.cpu_count()*0.23))
TARGET      = 6              # meta por algoritmo
POLL        = 25              # s entre sondeos
SETTLE      = 10              # s tras lanzar antes de comprobar pgrep
FAST        = {"GA", "PSO"}
SLOW        = {"ASO", "VCS"}
ALGS        = ["ASO", "ACO", "VCS", "PSO", "GA", "IWO"]

log = logging.getLogger("orch")


# ------------------------------------------------------------------ helpers
def count_running():
    try:
        r = subprocess.run(["pgrep", "-fc", "LovdogSwamplandMain4.py"],
                           capture_output=True, text=True, timeout=5)
        return int((r.stdout or "0").strip() or 0)
    except Exception:
        return 0

def _lovdog_pids():
    """{pid: ppid} de todos los procesos cuyo argv contiene LovdogSwamplandMain4.py."""
    try:
        out = subprocess.run(["ps", "-eo", "pid=,ppid=,args="],
                             capture_output=True, text=True, timeout=5)
    except Exception:
        return {}
    d = {}
    for line in out.stdout.splitlines():
        parts = line.strip().split(None, 2)
        if len(parts) < 3:
            continue
        try:
            pid, ppid = int(parts[0]), int(parts[1])
        except ValueError:
            continue
        if "LovdogSwamplandMain4.py" in parts[2]:
            d[pid] = ppid
    return d


def count_models():
    """Cuenta solo procesos raíz (modelos reales), no workers del Pool."""
    lov = _lovdog_pids()
    return sum(1 for pid, ppid in lov.items() if ppid not in lov)


def is_running(alg, mid):
    try:
        r = subprocess.run(
            ["pgrep", "-f", rf"LovdogSwamplandMain4.py.*\b{re.escape(alg)}\b.*\b{re.escape(mid)}\b"],
            capture_output=True, timeout=5)
        return r.returncode == 0
    except Exception:
        return False


def progress(alg, d, mid):
    p = BASE / d / f"{alg}_{mid}"
    if not p.is_dir():
        return 0
    return sum(1 for _ in p.glob("*.csv"))


def running_classes():
    """Return (has_fast, has_slow) según la línea de comandos de los procesos vivos."""
    try:
        r = subprocess.run(["pgrep", "-af", "LovdogSwamplandMain4.py"],
                           capture_output=True, text=True, timeout=5)
        out = " " + (r.stdout or "") + " "
    except Exception:
        return False, False
    has_fast = any(re.search(rf"\b{a}\b", out) for a in FAST)
    has_slow = any(re.search(rf"\b{a}\b", out) for a in SLOW)
    return has_fast, has_slow


def load_priority():
    entries = []
    if not PRIORITY_F.exists():
        log.error(f"No encuentro {PRIORITY_F}")
        return entries
    with open(PRIORITY_F) as f:
        for ln, line in enumerate(f, 1):
            line = line.split("#", 1)[0].strip()
            if not line:
                continue
            parts = line.split()
            if len(parts) != 3:
                log.warning(f"priority.txt:{ln} formato inválido: {line!r}")
                continue
            alg, d, mid = parts
            if alg not in ALGS:
                log.warning(f"priority.txt:{ln} algoritmo desconocido: {alg}")
                continue
            entries.append((alg, d, mid))
    return entries


def complete_counts(priority, started):
    counts = {}
    for alg, d, mid in priority:
        key = f"{alg}_{mid}"
        if key in started:
            p = progress(alg, d, mid)
            if p >= ITER:
                counts[alg] = counts.get(alg, 0) + 1
            continue
        p = progress(alg, d, mid)
        if p >= ITER:
            started.add(key)
            counts[alg] = counts.get(alg, 0) + 1
    return counts


def pick_next(priority, started, counts):
    """Elige el primer modelo de la cola que cumpla la regla de mezcla."""
    has_fast, has_slow = running_classes()
    fallback = None
    for entry in priority:
        alg, d, mid = entry
        key = f"{alg}_{mid}"
        if key in started:
            continue
        if d == "UNKNOWN" or not (BASE / d).is_dir():
            log.warning(f"DIR inválido para {key} ({d}); se omite")
            started.add(key)
            continue
        if progress(alg, d, mid) >= ITER:
            started.add(key)
            continue
        if counts.get(alg, 0) >= TARGET:
            started.add(key)             # ya cumplió, no hace falta
            continue
        if fallback is None:
            fallback = entry
        if not has_fast and alg not in FAST:
            continue
        if not has_slow and alg not in SLOW:
            continue
        return entry
    return fallback


def launch(alg, d, mid, dry=False):
    if dry:
        log.info(f"DRY-LAUNCH {alg}_{mid}  (dir={d})")
        return
    log.info(f"LAUNCH {alg}_{mid}  (dir={d})")
    try:
        subprocess.run([RUNNER, alg, f"-d={d}", mid], timeout=60)
    except subprocess.TimeoutExpired:
        log.warning(f"runner timeout {alg}_{mid}")
    time.sleep(SETTLE)
    if not is_running(alg, mid):
        log.warning(f"{alg}_{mid} no aparece en pgrep tras {SETTLE}s")


# ------------------------------------------------------------------ main
def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--once",    action="store_true")
    ap.add_argument("--status",  action="store_true")
    ap.add_argument("--reset",   action="store_true", help="vacía log de decisiones")
    args = ap.parse_args()

    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s %(levelname)s %(message)s",
        handlers=[logging.FileHandler(LOG_FILE),
                  logging.StreamHandler(sys.stdout)],
    )

    priority = load_priority()
    if not priority:
        log.error("priority.txt vacío"); return 1

    if args.status:
        started = set()
        counts = complete_counts(priority, started)
        print(f"{'Alg':<5} {'Cand':>5} {'Done':>5} {'Need':>5} {'Top-3 pendientes'}")
        for alg in ALGS:
            cand = [e for e in priority if e[0] == alg]
            done = counts.get(alg, 0)
            need = max(0, TARGET - done)
            pend = [(mid, progress(alg, d, mid)) for a, d, mid in cand
                    if progress(alg, d, mid) < ITER]
            pend.sort(key=lambda x: -x[1])
            top = ", ".join(f"{m}({p})" for m, p in pend[:3]) or "—"
            print(f"{alg:<5} {len(cand):>5} {done:>5} {need:>5} {top}")
        print(f"\nCorriendo ahora: {count_running()}")
        return 0

    if args.reset:
        for p in (LOG_FILE,):
            if p.exists(): p.unlink()

    started = set()
    try:
        while True:
            counts = complete_counts(priority, started)
            if all(counts.get(a, 0) >= TARGET for a in ALGS):
                log.info(f"TARGET {TARGET} alcanzado en todos los algoritmos"); break

            n = count_models()
            if n >= MAX_SLOTS:
                if args.once:
                    log.info(f"--once: {n}/{MAX_SLOTS} corriendo, salgo"); break
                time.sleep(POLL); continue

            entry = pick_next(priority, started, counts)
            if entry is None:
                log.info("cola agotada (o todo en TARGET)"); break

            alg, d, mid = entry
            started.add(f"{alg}_{mid}")
            launch(alg, d, mid, dry=args.dry_run)
            print("<ǚ>")
            if args.once:
                break
    except KeyboardInterrupt:
        log.info("Interrumpido; procesos en vuelo quedan vivos")
    finally:
        if not args.dry_run:
            log.info("Esperando a que terminen los procesos vivos…")
            while count_running() > 0:
                time.sleep(POLL)
            log.info("Sin procesos vivos")
    return 0


if __name__ == "__main__":
    sys.exit(main())

