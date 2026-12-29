#!/usr/bin/env python3
"""Conecta las reglas, agentes y hooks de claude/ con la configuración de Claude Code."""
import argparse
import json
from pathlib import Path
import shlex
import shutil

from install_modules import origin

LINKS = {"rules": Path("rules/global"), "agents": Path("agents")}


def is_managed(command, scripts):
    """Reconoce un script propio invocado solo, desde este repo o desde claude-config."""
    try:
        words = shlex.split(command)
    except ValueError:
        return False
    if len(words) != 1:
        return False
    path = Path(words[0])
    return path.name in scripts and path.parent.parts[-2:] in (
        ("claude", "hooks"), ("claude-config", "hooks"))


def merge_hooks(settings, config):
    wanted = json.loads((config / "hooks.json").read_text())
    scripts = {hook["command"] for groups in wanted.values() for group in groups for hook in group["hooks"]}
    missing = [name for name in sorted(scripts) if not (config / "hooks" / name).is_file()]
    if missing:
        raise ValueError(f"hooks.json nombra scripts que no existen: {', '.join(missing)}")

    merged = {}
    for event, groups in settings.get("hooks", {}).items():
        kept = []
        for group in groups:
            others = [hook for hook in group["hooks"] if not is_managed(hook.get("command", ""), scripts)]
            if others:
                kept.append({**group, "hooks": others})
        if kept:
            merged[event] = kept
    for event, groups in wanted.items():
        for group in groups:
            hooks = [{**hook, "command": shlex.quote(str(config / "hooks" / hook["command"]))}
                     for hook in group["hooks"]]
            merged.setdefault(event, []).append({**group, "hooks": hooks})
    return {**settings, "hooks": merged}


def pending_links(repo, claude_dir):
    """Devuelve los enlaces por crear. Se detiene ante contenido que no es de esta colección."""
    pending = []
    for name, relative in LINKS.items():
        link, target = claude_dir / name, repo / "claude" / relative
        if link.is_symlink():
            current = link.resolve()
            if current == target.resolve():
                continue
            # claude-config es el repo donde vivía esta configuración.
            root = current.parents[len(relative.parts) - 1]
            legacy = current == root / relative and root.name == "claude-config"
            same_collection = (current == root / relative and root.name == "claude" and root.is_dir()
                               and origin(repo) is not None and origin(root.parent) == origin(repo))
            if not (legacy or same_collection):
                raise ValueError(f"{link} apunta a {current}, que no es de esta colección. Se conservó.")
        elif link.exists():
            raise ValueError(f"{link} ya existe y no es un enlace. Mueve su contenido antes de instalar. Se conservó.")
        pending.append((link, target))
    return pending


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["prepare", "link"])
    parser.add_argument("--repo", required=True, type=Path)
    parser.add_argument("--claude-dir", required=True, type=Path)
    parser.add_argument("--settings", type=Path, help="prepare: archivo temporal donde se agregan los hooks")
    parser.add_argument("--backup", type=Path, help="link: carpeta donde se guardan los enlaces reemplazados")
    args = parser.parse_args()
    try:
        links = pending_links(args.repo, args.claude_dir)
        if args.action == "prepare":
            merged = merge_hooks(json.loads(args.settings.read_text()), args.repo / "claude")
            args.settings.write_text(json.dumps(merged, indent=2, ensure_ascii=False) + "\n")
        else:
            for link, target in links:
                if link.is_symlink():
                    shutil.move(str(link), str(args.backup / "claude" / link.name))
                link.symlink_to(target, target_is_directory=True)
    except (ValueError, OSError) as error:
        parser.exit(1, f"No se conectó la configuración de Claude: {error}\n")
