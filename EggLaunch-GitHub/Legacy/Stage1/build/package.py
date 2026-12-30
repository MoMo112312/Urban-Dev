"""Rebuild the standalone command-bar installer from the editable source."""
from pathlib import Path

build = Path(__file__).resolve().parent
project = build.parent
scripts = [
    ("shared", "ModuleScript", "Config", "Config"),
    ("services", "ModuleScript", "ProfileService", "ProfileService"),
    ("services", "ModuleScript", "PlotService", "PlotService"),
    ("serverRoot", "Script", "Bootstrap", "Bootstrap.server"),
    ("clientRoot", "LocalScript", "Hud", "Hud.client"),
]
embedded = []
for parent, kind, name, filename in scripts:
    text = (project / "src" / f"{filename}.luau").read_text(encoding="utf-8")
    assert "]===]" not in text
    embedded.append(f'source({parent}, "{kind}", "{name}", [===[\n{text}]===])')

sections = ["Preflight", "Models", "Hud", "Install"]
code = "\n".join((build / f"{part}.luau").read_text(encoding="utf-8") for part in sections)
assert code.count("-- EMBED_SOURCES") == 1
code = code.replace("-- EMBED_SOURCES", "\n".join(embedded))
(project / "InstallStage1.luau").write_text(code, encoding="utf-8")
