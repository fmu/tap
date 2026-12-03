#!/usr/bin/env python3
"""Pin Formula/ilspycmd.rb to the latest stable ilspycmd.any NuGet package.

`ilspycmd` on NuGet is a dotnet-tool shim; the executable payload is the
`ilspycmd.any` package, which bundles ILSpy's decompiler and every dependency.
This formula installs that payload directly, so the bump follows NuGet's flat
container (ILSpy's GitHub releases carry the GUI, not this tool).

The payload is framework-dependent: its runtimeconfig names one .NET major, and
the formula's `dotnet@<major>` dependency has to match it. The bump reads the
runtimeconfig from the package and refuses to pin a payload for another major
instead of writing a formula whose launcher cannot start.

Usage:
  python3 scripts/bump/ilspycmd.py            # pin the latest stable release
  python3 scripts/bump/ilspycmd.py --check    # verify the pin, write nothing
"""

from __future__ import annotations

import hashlib
import io
import json
import os
import re
import sys
import urllib.request
import zipfile

from _common import (
    fail,
    read,
    replace_sha_after_url,
    report,
    write,
)

FORMULA = "Formula/ilspycmd.rb"
INDEX_URL = "https://api.nuget.org/v3-flatcontainer/ilspycmd.any/index.json"
PACKAGE_URL = "https://api.nuget.org/v3-flatcontainer/ilspycmd.any/{version}/ilspycmd.any.{version}.nupkg"

_PIN = r"ilspycmd\.any/([^/]+)/"
_DOTNET = r'depends_on "dotnet@(\d+)"'
_STABLE = re.compile(r"^\d+(?:\.\d+)+$")
_TFM = re.compile(r"net(\d+)\.(\d+)")


def _fetch(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": "fmu-homebrew-bump"})
    try:
        with urllib.request.urlopen(request, timeout=300) as response:
            return response.read()
    except Exception as exc:  # noqa: BLE001 - report the exact failure
        fail(f"could not read {url}: {exc}")


def _latest_stable() -> str:
    body = json.loads(_fetch(INDEX_URL))
    versions = [version for version in body.get("versions", []) if _STABLE.fullmatch(version)]
    if not versions:
        fail(f"{INDEX_URL} lists no stable version")
    return max(versions, key=lambda version: tuple(int(part) for part in version.split(".")))


def _runtime_major(payload: bytes, version: str) -> int:
    """Read the .NET major the package's runtimeconfig targets."""
    try:
        archive = zipfile.ZipFile(io.BytesIO(payload))
        names = [
            name for name in archive.namelist() if name.endswith("ilspycmd.runtimeconfig.json")
        ]
        if len(names) != 1:
            fail(f"ilspycmd {version}: expected one runtimeconfig, found {len(names)}")
        runtime = json.loads(archive.read(names[0]))
    except (zipfile.BadZipFile, KeyError, json.JSONDecodeError) as exc:
        fail(f"ilspycmd {version}: cannot read the package runtimeconfig: {exc}")
    tfm = runtime.get("runtimeOptions", {}).get("tfm", "")
    match = _TFM.fullmatch(tfm)
    if not match:
        fail(f"ilspycmd {version}: unexpected runtime target {tfm!r}")
    return int(match.group(1))


def main() -> None:
    check = "--check" in sys.argv[1:]
    text = read(FORMULA)
    match = re.search(_PIN, text)
    if not match:
        fail(f"{FORMULA}: no ilspycmd.any package URL")
    pinned = match.group(1)

    if check:
        latest = _latest_stable()
        if pinned != latest:
            fail(f"{FORMULA} pins {pinned} but the latest stable ilspycmd is {latest}")
        report("ilspycmd", pinned, latest)
        return

    version = os.environ.get("RELEASE_TAG", "").strip() or _latest_stable()
    if version == pinned:
        report("ilspycmd", pinned, version)
        return

    payload = _fetch(PACKAGE_URL.format(version=version))
    dotnet = re.search(_DOTNET, text)
    if not dotnet:
        fail(f"{FORMULA}: no dotnet@<major> dependency")
    major = _runtime_major(payload, version)
    if int(dotnet.group(1)) != major:
        fail(
            f"ilspycmd {version} targets .NET {major}, but {FORMULA} depends on "
            f"dotnet@{dotnet.group(1)}; move the dotnet keg first"
        )

    asset = f"ilspycmd.any.{version}.nupkg"
    digest = hashlib.sha256(payload).hexdigest()
    text, count = re.subn(
        r"https://api\.nuget\.org/v3-flatcontainer/ilspycmd\.any/[^/\"]+/ilspycmd\.any\.[^/\"]+\.nupkg",
        PACKAGE_URL.format(version=version),
        text,
    )
    if count != 1:
        fail(f"{FORMULA}: expected one ilspycmd.any URL, found {count}")
    text = replace_sha_after_url(text, asset, digest, FORMULA)

    write(FORMULA, text)
    report("ilspycmd", pinned, version)


if __name__ == "__main__":
    main()
