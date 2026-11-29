#!/usr/bin/env python3
"""Reject user data and unexpected paths before publishing the PSC package."""

from pathlib import Path, PurePosixPath
import os
import re
import sys
import zipfile


archive_path = Path(sys.argv[1])
required = {
    "Apps/switchfin/app.ini",
    "Apps/switchfin/bin/psc/Switchfin",
    "Apps/switchfin/icon.jpg",
    "Apps/switchfin/readme.txt",
    "Apps/switchfin/LICENSE",
}
forbidden_names = {
    "config.json", "credentials.json", ".env", "id_rsa", "id_ed25519",
    "known_hosts", "ab_err.txt", "switchfin.log",
}
forbidden_suffixes = {".log", ".db", ".sqlite", ".pem", ".key"}
private_patterns = [
    re.compile(rb"[A-Za-z]:[/\\]Users[/\\]", re.I),
    re.compile(rb"/Users/[^/\s]+/(?:Documents|Downloads|Desktop|\.config)/", re.I),
    re.compile(rb"/home/[^/\s]+/(?:Documents|Downloads|Desktop|\.config)/", re.I),
    re.compile(rb"[A-Za-z]:[/\\]Apps[/\\]", re.I),
    re.compile(rb"Authorization\s*:\s*Bearer\s+\S+", re.I),
    re.compile(rb"(?:access_token|refresh_token|api_key|password)\s*[=:]\s*[\"']?[^\s\"']{8,}", re.I),
]

with zipfile.ZipFile(archive_path) as archive:
    names = set(archive.namelist())
    assert required <= names, f"Missing package entries: {sorted(required - names)}"
    for name in names:
        path = PurePosixPath(name)
        assert not path.is_absolute() and ".." not in path.parts, f"Unsafe path: {name}"
        assert path.parts[:2] == ("Apps", "switchfin"), f"Unexpected path: {name}"
        assert not any(part.lower() in {"home", "logs", "cache", "userdata"} for part in path.parts), name
        assert path.name.lower() not in forbidden_names, name
        assert path.suffix.lower() not in forbidden_suffixes, name
        if path.suffix.lower() in {".txt", ".ini", ".json", ".xml", ".md"}:
            data = archive.read(name)
            assert not any(pattern.search(data) for pattern in private_patterns), f"Private data in {name}"

    app_ini = archive.read("Apps/switchfin/app.ini").decode("utf-8")
    readme = archive.read("Apps/switchfin/readme.txt").decode("utf-8")
    binary = archive.read("Apps/switchfin/bin/psc/Switchfin")
    binary_private_patterns = private_patterns[:4]
    assert not any(pattern.search(binary) for pattern in binary_private_patterns), "Private path in executable"
    version_match = re.search(r"^Version=(\d+\.\d+\.\d+-psc)\r?$", app_ini, re.M)
    assert version_match, "Missing PSC package version"
    if os.environ.get("GITHUB_REF_NAME", "").endswith("-psc"):
        assert os.environ["GITHUB_REF_NAME"] == f"v{version_match.group(1)}", "Tag and app version differ"
    assert "private console" not in readme.lower() and "test checklist" not in readme.lower()
    assert "## Install" not in readme and "Extract it at the root" not in readme
    print(f"PSC package audit passed: {len(names)} files, no user data paths or credentials")
