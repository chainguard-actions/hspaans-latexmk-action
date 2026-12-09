<!-- markdownlint-disable -->

# Hardening Report: hspaans--latexmk-action/v2.1.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **hspaans--latexmk-action/v2.1.1** was hardened automatically. 3 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### unpinned-uses (severity: high)

Docker action image uses a mutable tag instead of a SHA digest: `image: 'docker://ghcr.io/hspaans/latexmk-action:2.1'`. Pin it to `ghcr.io/hspaans/latexmk-action@sha256:<digest> # 2.1`.

Locations:

- `action.yml:22`

### script-injection (severity: high)

Rule (b) applies here: data from the workflow is run through eval. entrypoint.sh builds `command_string` from the inputs `ACTION_OPTIONS` (inputs.options) and `ACTION_FILENAME` (inputs.filename) without quoting them, then runs `eval "$command_string"`. A value containing shell metacharacters (for example `; curl ... | sh` or `$(...)`) runs as a command inside the container. Fix: build a bash array, e.g. `cmd=(latexmk -pdf); cmd+=("$option"); cmd+=("$ACTION_FILENAME"); "${cmd[@]}"`, and drop the eval.

Locations:

- `entrypoint.sh:49`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/action.yml b/action.yml
index f20f68c..5a34dd8 100644
--- a/action.yml
+++ b/action.yml
@@ -20,7 +20,7 @@ inputs:
 
 runs:
   using: 'docker'
-  image: 'docker://ghcr.io/hspaans/latexmk-action:2.1'
+  image: 'docker://ghcr.io/hspaans/latexmk-action:2.1@sha256:6a184a9675f159b474b4d5001e4ae328686befd19029bf0903f2ad35c07e0f27'
   env:
     ACTION_FORMAT: ${{ inputs.format }}
     ACTION_FILENAME: ${{ inputs.filename }}

```

Locations:

- `action.yml`

## Iteration Notes

### Iteration 1

**Fixes applied:** unpinned-uses, script-injection, prior-fix

**Notes:**

Pinned runs.image to docker://ghcr.io/hspaans/latexmk-action:2.1@sha256:6a184a9675f159b474b4d5001e4ae328686befd19029bf0903f2ad35c07e0f27 (kept the scheme and tag; this re-applies the prior fix too). Rewrote entrypoint.sh to build the command as a bash array and run it with "${cmd[@]}" instead of eval. Upstream's eval honoured quotes inside the options, so I split ACTION_OPTIONS with the quote-aware xargs form, guarded so an empty value adds nothing and an unmatched quote stops the script. The -pdf/-pv/-pvc filtering still works as before, and the filename is passed as one quoted argument. The image is Debian-based, so bash is there for the #!/bin/bash shebang. Two things to know: (1) the published image was built before this change, so it still contains upstream's entrypoint.sh. The edited script only takes effect once the image is rebuilt from this Dockerfile. (2) I didn't pin the Dockerfile's debian:13.1-slim base image because the digest lookup failed, and no finding asked for it.

### Iteration 1

**Fixes applied:** publish-gate

**Notes:**

entrypoint.sh no longer splits ACTION_OPTIONS with xargs. It now uses an unquoted array assignment, options=($ACTION_OPTIONS), with a shellcheck SC2086 disable comment. This splits on whitespace and expands globs the same way upstream's unquoted $ACTION_OPTIONS did. Nothing is evaluated, and the rest of the option filtering is unchanged. I haven't run the action or the publish checks to confirm.

