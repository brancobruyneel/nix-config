# shellcheck shell=bash

input=$(cat)
dir=$(jq -r '.workspace.current_dir' <<<"$input")
branch=$(git -C "$dir" rev-parse --abbrev-ref HEAD 2>/dev/null || true)
pony=$(bash "$PONYTAIL_STATUSLINE")

readonly RESERVED_COLUMNS=6

jq -rj \
  --arg branch "$branch" \
  --arg pony "$pony" \
  --argjson cols "$(( ${COLUMNS:-80} - RESERVED_COLUMNS ))" '
  def c($n): "\u001b[38;5;\($n)m";
  def r: "\u001b[0m";
  def dim($s): c(244) + $s + r;

  def heat($p): if $p >= 85 then 167 elif $p >= 60 then 179 else 108 end;

  def bar($p):
    (($p / 12.5) | floor | if . > 8 then 8 else . end) as $f
    | c(heat($p)) + (("█" * $f) // "") + c(240) + (("░" * (8 - $f)) // "") + r;

  def money:
    (. * 100 | round) as $cents
    | "$\($cents / 100 | floor).\("0" + ($cents % 100 | tostring) | .[-2:])";

  def width: gsub("\u001b\\[[0-9;]*m"; "") | length + ([scan("📁")] | length);

  def sep: dim(" │ ");

  [
    c(110) + .model.display_name + r
      + (if .fast_mode then c(179) + " FAST" + r else "" end)
      + (.effort.level // "" | if . == "" then "" else dim(" " + .) end),

    dim("📁 ") + c(150)
      + (.worktree.name // .workspace.git_worktree
         // (.workspace.current_dir | split("/") | last)) + r
      + (if $branch == "" then "" else dim(" ⎇ " + $branch) end)
  ] as $left

  | [
    (((.context_window.used_percentage // 0) | floor) as $ctx
      | bar($ctx) + c(heat($ctx)) + " \($ctx)%" + r),

    (.cost.total_cost_usd // 0 | dim(money)),

    (.rate_limits.five_hour.used_percentage // null
      | if . == null then empty
        else (floor) as $p | c(heat($p)) + "limit \($p)%" + r end),

    (.pr.number // null | if . == null then empty else dim("#\(.)") end),

    ($pony | if . == "" then empty else . end)
  ] as $right

  | ($left | join(sep)) as $l
  | ($right | join(sep)) as $rt
  | ($cols - ($l | width) - ($rt | width)) as $gap
  | if $gap < 2 then $l + sep + $rt else $l + (" " * $gap) + $rt end
' <<<"$input"
