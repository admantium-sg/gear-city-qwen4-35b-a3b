#!/usr/bin/env bash
set -o pipefail

REPO_DIR=/workspace/gear-city-qwen4-35b-a3b
MODEL="unsloth/Qwen4-35B-A3B-GGUF"
MAX_RETRIES="${1:-4}"

cd "$REPO_DIR" || exit 1 

TASK=$(cat <<'EOF'
Check the source code for any bugs. Work incrementally: discover, verify, then put them in BUGS.md with name, description, and code lines. Then, read BUGS.md, and one by one, fix the bug, mark it completed in BUGS.md, and commit the source code changes (do not commit BUGS.md). Use the gh-pr skill to create a feature branch, commit, push, create a PR, review, merge, and check that the new release is there.
Work in batches. Read 400 source code lines, stop. Identify potential bugs in these lines. Report to BUGS.md. Then consider the next 400 lines. Track your work about checked lines also in BUGS.md.
EOF
)

CONTINUE_PROMPT="Continue where you stopped. Keep reasoning to a few sentences per decision, then make the next concrete tool call. Do not re-read files you already read. Follow the design decisions."
FORCE_PROMPT="Stop reasoning now. Write the code for the next unimplemented item."

prompt="$TASK"; cont=(); n=0
while true; do
  out=$(mktemp)
  pi "${cont[@]}" --model "$MODEL" --mode json -p "$prompt" | tee "$out"

  if grep -qiE 'truncated before completion|"stopReason":"length"' "$out"; then
    rm -f "$out"
    n=$((n+1))
    if (( n > MAX_RETRIES )); then
      echo ">>> truncated $n times in a row, stopping" >&2
      exit 2
    fi
    cont=(-c)
    if (( n == 1 )); then prompt="$CONTINUE_PROMPT"; else prompt="$FORCE_PROMPT"; fi
    echo ">>> truncated, retry $n/$MAX_RETRIES" >&2
    continue
  fi
  rm -f "$out"; break
done
