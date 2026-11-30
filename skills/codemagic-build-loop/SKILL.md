---
name: codemagic-build-loop
description: Start a Codemagic build, wait for it, find the failing step and fix it, using the Codemagic REST API v3 with curl. Use when asked to run, watch or debug a Codemagic build, or to iterate on codemagic.yaml until it passes.
---

# Codemagic build loop (REST API v3)

Push a change, start a build, wait, read what failed, fix, repeat. Everything below is plain `curl` and `jq`.

## Setup

- Token: Codemagic > Account settings > API token. Keep it in `CM_API_TOKEN`; never write it into files or commit it.
- Base URL: `https://codemagic.io/api/v3`. Header: `x-auth-token: $CM_API_TOKEN`.
- App id: in the app's URL (`codemagic.io/app/<APP_ID>`). Keep it in `CM_APP_ID`.
- The schema is at https://codemagic.io/api/v3/schema (JSON: `/schema/openapi.json`). Check it when a field is unclear.

```bash
api() { curl -fsS -H "x-auth-token: $CM_API_TOKEN" -H "content-type: application/json" "$@"; }
B=https://codemagic.io/api/v3
```

## 1. Push first

Builds run the revision that is on the remote. Commit and push the branch (or tag) before starting. Check `codemagic.yaml` locally first against the schema at https://codemagic.io/codemagic-schema.json (for example with Python `jsonschema` after loading the yaml with `pyyaml`, or any JSON Schema validator).

## 2. Start a build

```bash
ID=$(api -X POST "$B/apps/$CM_APP_ID/builds" \
  -d '{"workflow_id":"e2e-ios","branch":"main"}' | jq -r .data.id)
```

- `workflow_id` is the key under `workflows:` in `codemagic.yaml`.
- Send exactly one of `branch` or `tag`.
- Optional: `environment` (extra variables for this build), `labels`, `instance_type`.
- Builds started through the API ignore the workflow's `triggering` rules, so a tag-only workflow can be started on a branch.

## 3. Wait

Poll `GET $B/builds/$ID` about every 20 seconds. `.data.status` moves through `initializing`, `queued`, `waiting`, `preparing`, `fetching`, `testing`, `building`, `publishing`, `finishing` and ends as `finished`, `failed`, `canceled`, `timeout` or `skipped`.

```bash
while :; do
  S=$(api "$B/builds/$ID" | jq -r .data.status)
  case "$S" in finished|failed|canceled|timeout|skipped) break;; esac
  sleep 20
done; echo "$S"
```

Run long waits in the background. Do not poll faster than every 15 seconds.

## 4. Find the failing step

`GET $B/builds/$ID/actions` lists the steps (`name`, `status`, `started_at`, `finished_at`, `has_test_results`). The first step with a failed status is the one to look at. Steps after a failure are skipped.

```bash
api "$B/builds/$ID/actions" | jq -r '.data[] | "\(.status)\t\(.name)"'
```

## 5. Read the output

Step logs come from the v1 host, `https://api.codemagic.io`, with the same `x-auth-token`.

```bash
V1=https://api.codemagic.io
# step ids come from the v3 actions list in step 4
SID=$(api "$B/builds/$ID/actions" | jq -r '.data[] | select(.name=="Run e2e") | .id')
api "$V1/builds/$ID/step/$SID" | sed -E 's/<[^>]+>//g'
```

- The response is the step's console output with HTML colour markup (`<span style=...>`). The `sed` strips it; HTML entities such as `&gt;` remain.
- `has_test_results` on an action tells you whether the step has a test report. Upload the JUnit file as an artifact to read it.
- `.data.artifacts` on the build lists produced files. In the e2e sample every run also uploads `e2e/.e2e/run.log`, `junit.xml` and `report.json`. Each artifact has a `short_lived_download_url`: `api "$B/builds/$ID" | jq -r '.data.artifacts[] | select(.name=="run.log") | .short_lived_download_url'`, then `curl -L` it. A download that opens as text or JSON instead of the file means it was refused.

Read the error in the log, not just the step name. For e2e failures, look for the test name and the assertion that failed.

## 6. Fix and repeat

Change the code or the yaml, commit, push, start again. After two failed attempts on the same error, stop and re-read the log: a third guess is rarely the fix.

## Rules

- Cancel a build you no longer need: `POST $B/builds/$ID/cancel`. Builds cost minutes.
- Do not start several builds of the same workflow in parallel unless asked.
- Release workflows may publish. Never start one (tag workflows, anything with `publishing:`) without being asked.
- Variables and secrets are the user's. Do not print them or put them in logs.
- Report outcomes plainly: build id, workflow, final status, the failing step, and what you changed.
