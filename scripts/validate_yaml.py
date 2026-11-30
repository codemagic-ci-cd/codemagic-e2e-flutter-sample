#!/usr/bin/env python3
"""Validate codemagic.yaml against the official schema, twice:

1. as it is, and
2. with every "#| " line uncommented (the "ship it for real" version),

so the commented-out signing and publishing blocks cannot rot unnoticed.

    pip install pyyaml jsonschema
    python3 scripts/validate_yaml.py
"""
import json, re, sys, urllib.request
import yaml
from jsonschema import Draft7Validator

SCHEMA = "https://codemagic.io/codemagic-schema.json"
src = open("codemagic.yaml").read()
variants = {
    "as shipped": src,
    "with #| blocks enabled": re.sub(r"(?m)^(\s*)#\| ?", r"\1", src),
}
schema = json.load(urllib.request.urlopen(SCHEMA))
failed = False
for name, text in variants.items():
    errors = list(Draft7Validator(schema).iter_errors(yaml.safe_load(text)))
    print(f"{name}: {'ok' if not errors else str(len(errors)) + ' error(s)'}")
    for e in errors:
        failed = True
        print("  ", "/".join(map(str, e.path)), "-", e.message[:200])
sys.exit(1 if failed else 0)
