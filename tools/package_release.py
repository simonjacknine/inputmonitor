"""Build the installable Input Monitor ZIP from a version-matched checkout."""
import hashlib
from pathlib import Path, PurePosixPath
import re
import sys
import zipfile


REQUIRED_ART = {
    "InputMonitor/Art/Rounded.tga",
    "InputMonitor/Art/PlayStation.tga", "InputMonitor/Art/Xbox.tga",
    *(f"InputMonitor/Art/Mouse/{name}.tga" for name in (
        "button", "sport", "ergo", "mmo", "trackball", "retro",
        "ember", "jade", "cinder", "glacier", "cloud",
    )),
}


def build(root, tag, output):
    match = re.fullmatch(r"v([0-9]+\.[0-9]+\.[0-9]+)(?:-hotfix)?", tag)
    if not match:
        raise ValueError(f"Unsupported release tag: {tag}")
    addon = root / "InputMonitor"
    toc = addon / "InputMonitor.toc"
    lines = toc.read_text(encoding="utf-8-sig").splitlines()
    versions = [line.partition(":")[2].strip() for line in lines if line.startswith("## Version:")]
    if versions != [match[1]]:
        raise ValueError(f"Release tag {tag} differs from TOC version {versions}")
    files = {f"InputMonitor/{toc.name}": toc, "InputMonitor/LICENSE": root / "LICENSE"}
    for line in lines:
        entry = line.strip().replace("\\", "/")
        if not entry or entry.startswith("#"):
            continue
        path = PurePosixPath(entry)
        if path.is_absolute() or ".." in path.parts or path.suffix not in {".lua", ".xml"}:
            raise ValueError(f"Unexpected TOC entry: {entry}")
        files[f"InputMonitor/{path}"] = addon / path
    for art in sorted((addon / "Art").rglob("*")):
        if art.is_file() and art.suffix.lower() in {".tga", ".blp"}:
            files[art.relative_to(root).as_posix()] = art
    if "InputMonitor/Core.lua" not in files:
        raise ValueError("Missing InputMonitor/Core.lua in TOC")
    missing = REQUIRED_ART.difference(files)
    if missing:
        raise ValueError(f"Missing artwork: {', '.join(sorted(missing))}")
    contents = {name: path.read_bytes() for name, path in files.items()}
    output.mkdir(parents=True, exist_ok=True)
    package = output / f"InputMonitor-{tag[1:]}.zip"
    checksums = output / "SHA256SUMS.txt"
    if package.exists() or checksums.exists():
        raise FileExistsError("Release artifacts already exist")
    with zipfile.ZipFile(package, "x", zipfile.ZIP_DEFLATED) as archive:
        for name, data in sorted(contents.items()):
            info = zipfile.ZipInfo(name, (2026, 1, 1, 0, 0, 0))
            archive.writestr(info, data, compress_type=zipfile.ZIP_DEFLATED)
    with zipfile.ZipFile(package) as archive:
        if archive.testzip() or set(archive.namelist()) != set(contents):
            raise ValueError("Release ZIP failed verification")
        for name, data in contents.items():
            if archive.read(name) != data:
                raise ValueError(f"Corrupted ZIP entry: {name}")
    digest = hashlib.sha256(package.read_bytes()).hexdigest()
    with checksums.open("x", encoding="ascii") as file:
        file.write(f"{digest}  {package.name}\n")
    print(f"Verified {package.name}")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("Usage: package_release.py vX.Y.Z OUTPUT_DIRECTORY")
    build(Path(__file__).resolve().parents[1], sys.argv[1], Path(sys.argv[2]))
