#!/usr/bin/env bash
# ============================================================
# run_all.sh — รัน demo ทั้งหมดตามลำดับ
#
# วิธีรัน:
#   bash scripts/run_all.sh
#
# หมายเหตุ:
#   - ต้องการ macOS หรือ Linux (หรือ Git Bash / WSL บน Windows)
#   - Ruby Box demo ต้องการ Ruby 4.0+
#   - ZJIT demo เป็น optional — ถ้าไม่รองรับจะ skip อัตโนมัติ
# ============================================================

set -e

RUBY=${RUBY:-ruby}
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$ROOT_DIR"

# ─────────────────────────────────────────────────────────────
# แสดงข้อมูลเบื้องต้น
# ─────────────────────────────────────────────────────────────
echo "══════════════════════════════════════════════════════"
echo "  Ruby 4 Tech Talk — Run All Demos"
echo "  Ruby: $($RUBY -v)"
echo "══════════════════════════════════════════════════════"
echo

# ─────────────────────────────────────────────────────────────
# ฟังก์ชัน helper
# ─────────────────────────────────────────────────────────────
separator() {
  echo
  echo "──────────────────────────────────────────────────────"
  echo "  $1"
  echo "──────────────────────────────────────────────────────"
  echo
}

try_run() {
  local cmd="$1"
  local label="$2"
  echo "▶ $label"
  if eval "$cmd" 2>/dev/null; then
    echo
  else
    echo "  ⚠️  ข้ามไป: ไม่สามารถรันได้ ($label)"
    echo
  fi
}

# ─────────────────────────────────────────────────────────────
# Language Changes และ Core Updates (รันได้บน Ruby ทุก version)
# ─────────────────────────────────────────────────────────────
separator "Demo 05 — Language Changes"
$RUBY demos/05_language_changes.rb

separator "Demo 06 — Core Updates"
$RUBY demos/06_core_updates.rb

# ─────────────────────────────────────────────────────────────
# Ractor Demo
# ─────────────────────────────────────────────────────────────
separator "Demo 07 — Ractor"
$RUBY demos/07_ractor_demo.rb

# ─────────────────────────────────────────────────────────────
# Ruby Box Demo (ต้องการ RUBY_BOX=1 และ Ruby 4.0+)
# ─────────────────────────────────────────────────────────────
separator "Demo 01 — Ruby Box: Constants (ต้องการ Ruby 4.0+)"
RUBY_BOX=1 $RUBY demos/01_ruby_box_constants.rb || {
  echo "  ⚠️  Ruby Box ไม่รองรับ — ข้ามไป"
  echo "       ต้องการ: RUBY_BOX=1 + Ruby 4.0+"
}
echo

separator "Demo 02 — Ruby Box: Monkey Patch (ต้องการ Ruby 4.0+)"
RUBY_BOX=1 $RUBY demos/02_ruby_box_monkey_patch.rb || {
  echo "  ⚠️  Ruby Box ไม่รองรับ — ข้ามไป"
}
echo

# ─────────────────────────────────────────────────────────────
# YJIT Demo
# ─────────────────────────────────────────────────────────────
separator "Demo 03 — YJIT Benchmark (Interpreter)"
$RUBY demos/03_yjit_benchmark.rb

separator "Demo 03 — YJIT Benchmark (YJIT)"
if $RUBY --yjit -e "exit" 2>/dev/null; then
  $RUBY --yjit demos/03_yjit_benchmark.rb
else
  echo "  ⚠️  --yjit ไม่รองรับใน Ruby build นี้ — ข้ามไป"
fi
echo

# ─────────────────────────────────────────────────────────────
# ZJIT Demo (optional — ต้องการ Ruby 4.0+ build พิเศษ)
# ─────────────────────────────────────────────────────────────
separator "Demo 04 — JIT Comparison (Interpreter)"
$RUBY demos/04_zjit_benchmark.rb

separator "Demo 04 — JIT Comparison (YJIT)"
if $RUBY --yjit -e "exit" 2>/dev/null; then
  $RUBY --yjit demos/04_zjit_benchmark.rb
else
  echo "  ⚠️  --yjit ไม่รองรับ — ข้ามไป"
fi
echo

separator "Demo 04 — JIT Comparison (ZJIT) [optional]"
if $RUBY --zjit -e "exit" 2>/dev/null; then
  $RUBY --zjit demos/04_zjit_benchmark.rb
else
  echo "  ⚠️  --zjit ไม่รองรับใน Ruby build นี้ — ข้ามไป"
  echo "      ต้องการ Ruby 4.0+ ที่ build พร้อม ZJIT support"
fi
echo

# ─────────────────────────────────────────────────────────────
# สรุป
# ─────────────────────────────────────────────────────────────
echo "══════════════════════════════════════════════════════"
echo "  รัน demo ครบแล้ว!"
echo
echo "  สำหรับ benchmark เปรียบเทียบ JIT:"
echo "    bash scripts/compare_jit.sh"
echo
echo "  สำหรับ benchmark methodology:"
echo "    bash scripts/benchmark_all.sh"
echo "══════════════════════════════════════════════════════"
