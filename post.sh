#!/bin/bash
set -e
cd "$(dirname "$0")"

# Colors
BOLD='\033[1m'
DIM='\033[2m'
GREEN='\033[32m'
CYAN='\033[36m'
RESET='\033[0m'

slugify() {
  echo "$1" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g; s/--*/-/g; s/^-//; s/-$//'
}

cmd_new() {
  # Title
  printf "${BOLD}Title:${RESET} "
  read -r title
  [ -z "$title" ] && echo "Title required." && exit 1

  # Type
  printf "${BOLD}Type${RESET} ${DIM}[daily]/long:${RESET} "
  read -r type
  type="${type:-daily}"

  # Tags
  printf "${BOLD}Tags${RESET} ${DIM}(comma-separated, e.g. cyber,ai):${RESET} "
  read -r tags_raw
  if [ -n "$tags_raw" ]; then
    tags=$(echo "$tags_raw" | sed 's/ *, */,/g; s/,/, /g')
    tags="[${tags}]"
  else
    tags="[]"
  fi

  # Link (daily only)
  link=""
  if [ "$type" = "daily" ]; then
    printf "${BOLD}Link${RESET} ${DIM}(optional URL):${RESET} "
    read -r link
  fi

  # Generate slug and date
  slug=$(slugify "$title")
  date=$(date +"%Y-%m-%dT%H:%M:%S%z" | sed 's/\([0-9][0-9]\)$/:\1/')
  year=$(date +"%Y")
  month=$(date +"%m")
  filepath="content/posts/${slug}.md"

  # Check for collision
  if [ -f "$filepath" ]; then
    echo "File already exists: $filepath"
    exit 1
  fi

  # Build frontmatter
  {
    echo "---"
    echo "title: \"${title}\""
    [ "$type" = "long" ] && echo "url: \"/${slug}/\""
    echo "date: ${date}"
    echo "type: ${type}"
    echo "tags: ${tags}"
    echo "draft: true"
    [ -n "$link" ] && echo "link: \"${link}\""
    echo "---"
    echo ""
    echo "Write here."
  } > "$filepath"

  echo ""
  printf "${GREEN}Created:${RESET} ${filepath}\n"
  if [ "$type" = "daily" ]; then
    printf "${DIM}Preview URL: /${year}/${month}/${slug}/${RESET}\n"
  else
    printf "${DIM}Preview URL: /${slug}/${RESET}\n"
  fi
  echo ""

  # Start Hugo with draft support (restart if running without it)
  if pgrep -f "hugo server" > /dev/null 2>&1; then
    if ! pgrep -af "hugo server" | grep -q "buildDrafts"; then
      pkill -f "hugo server" 2>/dev/null
      sleep 1
      printf "${CYAN}Restarting Hugo with draft support...${RESET}\n"
      hugo server --buildDrafts --buildFuture --navigateToChanged --port 1313 > /dev/null 2>&1 &
      sleep 2
    else
      printf "${DIM}Hugo server already running at http://localhost:1313/${RESET}\n"
    fi
  else
    printf "${CYAN}Starting Hugo dev server...${RESET}\n"
    hugo server --buildDrafts --buildFuture --navigateToChanged --port 1313 > /dev/null 2>&1 &
    sleep 2
  fi
  printf "${GREEN}Preview: http://localhost:1313/${RESET}\n"

  # Open post in editor
  if [ -n "$EDITOR" ]; then
    $EDITOR "$filepath" &
  fi

  # Open preview in browser
  if [ "$type" = "daily" ]; then
    open "http://localhost:1313/${year}/${month}/${slug}/"
  else
    open "http://localhost:1313/${slug}/"
  fi

  echo ""
  printf "${BOLD}When done:${RESET}\n"
  printf "  ${CYAN}./post.sh publish${RESET}  — removes draft flag, commits, pushes\n"
  printf "  ${CYAN}./post.sh discard${RESET}  — deletes the draft\n"
}

cmd_publish() {
  # Find draft posts
  drafts=$(grep -rl '^draft: true' content/posts/ 2>/dev/null || true)
  if [ -z "$drafts" ]; then
    echo "No drafts found."
    exit 0
  fi

  echo "${BOLD}Drafts:${RESET}"
  echo "$drafts" | while read -r f; do
    title=$(grep '^title:' "$f" | head -1 | sed 's/title: "//; s/"$//')
    printf "  ${GREEN}%s${RESET}  %s\n" "$(basename "$f")" "$title"
  done
  echo ""

  # Remove draft flag from all drafts
  echo "$drafts" | while read -r f; do
    sed -i '' 's/^draft: true/draft: false/' "$f"
  done

  # Commit and push
  git add -A
  count=$(echo "$drafts" | wc -l | tr -d ' ')
  if [ "$count" -eq 1 ]; then
    title=$(grep '^title:' $drafts | head -1 | sed 's/title: "//; s/"$//')
    git commit -m "new post: ${title}"
  else
    git commit -m "new posts (${count})"
  fi
  git push

  printf "\n${GREEN}Published and deployed.${RESET} Live in ~30 seconds.\n"
}

cmd_discard() {
  drafts=$(grep -rl '^draft: true' content/posts/ 2>/dev/null || true)
  if [ -z "$drafts" ]; then
    echo "No drafts found."
    exit 0
  fi

  echo "Discarding:"
  echo "$drafts"
  echo ""
  printf "Are you sure? [y/N] "
  read -r confirm
  if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
    echo "$drafts" | xargs rm
    # Restart Hugo to clear cached pages
    if pgrep -f "hugo server" > /dev/null 2>&1; then
      pkill -f "hugo server" 2>/dev/null
      sleep 1
      hugo server --buildDrafts --buildFuture --navigateToChanged --port 1313 > /dev/null 2>&1 &
      sleep 2
    fi
    echo "Deleted."
  fi
}

cmd_stop() {
  pkill -f "hugo server" 2>/dev/null && echo "Hugo server stopped." || echo "No server running."
}

# Route commands
case "${1:-new}" in
  new)     cmd_new ;;
  publish) cmd_publish ;;
  discard) cmd_discard ;;
  stop)    cmd_stop ;;
  *)
    echo "Usage: ./post.sh [new|publish|discard|stop]"
    ;;
esac
