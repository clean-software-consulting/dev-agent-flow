#!/usr/bin/env bash
#
# Waits until an open pull request has a review requested from the current gh account, prints one line per
# request and exits.
#
# Usage: wait-for-review-request.sh [--repo OWNER/REPO] [--owner LOGIN] [PR to skip]...
#   --repo   repository to watch; default: the repository of the current checkout.
#   --owner  project owner: requests to the owner always count, requests to others only when the owner made them.
#            Without it, every request counts.
# Output (tab-separated), oldest pull request first: number, author and who asked for the review.
# With pull requests to skip, or requests that do not count, it also exits with no output after 30 minutes, so the
# agent can check them again.
# Exit status 1: the GitHub API failed several times in a row, or at startup. Exit status 2: invalid arguments.
#
# It polls the API instead of using a webhook: `gh webhook forward` takes one person per repository and is meant
# for development, and a request made while the script is stopped would be lost.
set -euo pipefail

readonly INTERVAL_SECONDS="${REVIEW_INTERVAL_SECONDS:-60}"
readonly RECHECK_SECONDS="${REVIEW_RECHECK_SECONDS:-1800}"
readonly CALL_TIMEOUT_SECONDS=60
readonly MAX_FAILURES=5

repo=''
owner=''
skipped=' '
while [ "$#" -gt 0 ]; do
  case "$1" in
    --repo | --owner)
      [ "$#" -ge 2 ] || { echo "$1 needs a value" >&2; exit 2; }
      if [ "$1" = --repo ]; then repo="$2"; else owner="$2"; fi
      shift 2 ;;
    *[!0-9]* | '') echo "Unknown argument: $1" >&2; exit 2 ;;
    *) skipped+="$1 "; shift ;;
  esac
done

# Runs gh with a time limit when the timeout command exists, so a stuck connection does not hang the loop.
gh_call() {
  if command -v timeout >/dev/null; then
    timeout "$CALL_TIMEOUT_SECONDS" gh "$@"
  else
    gh "$@"
  fi
}

# A failure here is an API failure too: exit 1, as the usage says.
if [ -z "$repo" ]; then
  repo="$(gh_call repo view --json nameWithOwner --jq .nameWithOwner)" || { echo "Could not read the repository." >&2; exit 1; }
fi
me="$(gh_call api user --jq .login)" || { echo "Could not read the GitHub account." >&2; exit 1; }
readonly repo owner skipped me

# Open, non-draft pull requests with a review requested from the current account: number and author.
requested_prs() {
  gh_call pr list --repo "$repo" --state open --limit 200 --json number,isDraft,author,reviewRequests --jq \
    "sort_by(.number) | .[] | select(.isDraft | not) | select(any(.reviewRequests[]; .login == \"$me\")) | [.number, .author.login] | @tsv"
}

# Who made the last review request to the current account on the pull request.
last_requester() {
  gh_call api "repos/$repo/issues/$1/timeline" --paginate --jq \
    ".[] | select(.event == \"review_requested\" and .requested_reviewer.login == \"$me\") | .review_requester.login" |
    tail -n 1
}

# Whether a request counts: always without an owner; with one, when made to or by the owner.
request_counts() {
  [ -z "$owner" ] || [ "$me" = "$owner" ] || [ "$1" = "$owner" ]
}

# Stores in `requests` the requests that count, and warns once about each one that does not.
requests=''
warned=' '
load_requests() {
  local prs number author requester found=''
  prs="$(requested_prs)" || return 1
  while IFS=$'\t' read -r number author; do
    if [ -z "$number" ] || [[ "$skipped" == *" $number "* ]]; then continue; fi
    requester="$(last_requester "$number")" || return 1
    if request_counts "$requester"; then
      found+="$number"$'\t'"$author"$'\t'"${requester:-unknown}"$'\n'
    elif [[ "$warned" != *" $number "* ]]; then
      echo "PR $number skipped: the request from ${requester:-unknown} does not count, only one from $owner." >&2
      warned+="$number "
    fi
  done <<<"$prs"
  requests="$found"
}

failures=0
while :; do
  if load_requests; then
    failures=0
    if [ -n "$requests" ]; then
      printf '%s' "$requests"
      exit 0
    fi
  else
    failures=$((failures + 1))
    if [ "$failures" -ge "$MAX_FAILURES" ]; then
      echo "The GitHub API failed $failures times in a row." >&2
      exit 1
    fi
  fi

  if { [ "$skipped" != ' ' ] || [ "$warned" != ' ' ]; } && [ "$SECONDS" -ge "$RECHECK_SECONDS" ]; then exit 0; fi
  sleep "$INTERVAL_SECONDS"
done
