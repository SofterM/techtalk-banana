#!/usr/bin/env bash
# ============================================================
# benchmark_all.sh — รัน Benchmark Methodology ครบทั้ง 3 mode
#
# วิธีรัน:
#   bash scripts/benchmark_all.sh
#
# สิ่งที่จะเห็น:
#   Benchmark methodology demo รัน 3 แบบ:
#   Interpreter / YJIT / ZJIT (ถ้ารองรับ)
#
# ข้อควรระวัง:
#   - ZJIT ต้องการ Ruby 4.0+ build พิเศษ
#   - ถ้า ZJIT ไม่รองรับจะ skip อัตโนมัติ
#   - ผลลัพธ์เป็น demo ไม่ใช่ production benchmark
# ============================================================

set -e

RUBY=${RUBY:-ruby}
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$ROOT_DIR"

echo "══════════════════════════════════════════════════════"
echo "  Ruby 4 Tech Talk — Benchmark Methodology"
echo "  Ruby: $($RUBY -v)"
echo "══════════════════════════════════════════════════════"
echo
echo "  จะรัน 3 workload ใน 3 mode:"
echo "    Workload 1: CPU-bound (hot path computation)"
echo "    Workload 2: Object-heavy (allocation)"
echo "    Workload 3: Mixed (string + computation)"
echo
echo "  ⚠️  benchmark นี้เป็น demo เพื่อสอน concept"
echo "      ผลจริงต้องวัดกับ workload จริงของ application"
echo

# ─────────────────────────────────────────────────────────────
# Interpreter — baseline
# ─────────────────────────────────────────────────────────────
echo "══════════════════════════════════════════════════════"
echo "  == Benchmark: Interpreter (baseline) =="
echo "══════════════════════════════════════════════════════"
echo
$RUBY demos/08_benchmark_methodology.rb
echo

# ─────────────────────────────────────────────────────────────
# YJIT
# ─────────────────────────────────────────────────────────────
echo "══════════════════════════════════════════════════════"
echo "  == Benchmark: YJIT =="
echo "══════════════════════════════════════════════════════"
echo
if $RUBY --yjit -e "exit" 2>/dev/null; then
  $RUBY --yjit demos/08_benchmark_methodology.rb
else
  echo "  ⚠️  --yjit ไม่รองรับใน Ruby build นี้ — ข้ามไป"
fi
echo

# ─────────────────────────────────────────────────────────────
# ZJIT (optional)
# ─────────────────────────────────────────────────────────────
echo "══════════════════════════════════════════════════════"
echo "  == Benchmark: ZJIT (experimental) =="
echo "══════════════════════════════════════════════════════"
echo
if $RUBY --zjit -e "exit" 2>/dev/null; then
  $RUBY --zjit demos/08_benchmark_methodology.rb
else
  echo "  ⚠️  --zjit ไม่รองรับใน Ruby build นี้ — ข้ามไป"
  echo
  echo "      ต้องการ Ruby 4.0+ ที่ build พร้อม ZJIT"
  echo "      ดูวิธีติดตั้งใน README.md"
fi
echo

echo "══════════════════════════════════════════════════════"
echo "  เสร็จสิ้น! สิ่งที่ควรสังเกตจากผล:"
echo
echo "  CPU-bound workload:"
echo "    YJIT/ZJIT น่าจะให้ IPS สูงกว่า Interpreter"
echo
echo "  Object-heavy workload:"
echo "    ผลอาจต่างกันน้อยกว่า (GC เป็น bottleneck มากกว่า)"
echo
echo "  Mixed workload:"
echo "    ผลขึ้นกับสัดส่วน CPU vs allocation"
echo
echo "  สรุป: JIT ไม่ได้ทำให้ทุก workload เร็วขึ้นเท่ากัน"
echo "══════════════════════════════════════════════════════"
