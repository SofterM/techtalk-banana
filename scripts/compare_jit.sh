#!/usr/bin/env bash
# ============================================================
# compare_jit.sh — เปรียบเทียบ Interpreter / YJIT / ZJIT
#
# วิธีรัน:
#   bash scripts/compare_jit.sh
#
# สิ่งที่จะเห็น:
#   IPS ของแต่ละ mode — เปรียบเทียบ Interpreter vs YJIT vs ZJIT
#
# ข้อควรระวัง:
#   - ZJIT ต้องการ Ruby 4.0+ ที่ build พร้อม ZJIT
#   - ถ้า ZJIT ไม่รองรับจะ skip อัตโนมัติ
#   - ผลลัพธ์เป็น demo เท่านั้น ไม่ใช่ production benchmark
# ============================================================

set -e

RUBY=${RUBY:-ruby}
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$ROOT_DIR"

echo "══════════════════════════════════════════════════════"
echo "  Ruby 4 Tech Talk — JIT Comparison"
echo "  Ruby: $($RUBY -v)"
echo "══════════════════════════════════════════════════════"
echo
echo "  ⚠️  ผลลัพธ์เป็น demo — ไม่ใช่ production benchmark"
echo "      ต้องมี warmup และวัดกับ workload จริงของ application"
echo

# ─────────────────────────────────────────────────────────────
# Interpreter — baseline
# ─────────────────────────────────────────────────────────────
echo "══════════════════════════════════════════════════════"
echo "  == Interpreter (baseline) =="
echo "══════════════════════════════════════════════════════"
echo
$RUBY demos/04_zjit_benchmark.rb
echo

# ─────────────────────────────────────────────────────────────
# YJIT — mature, production-ready
# ─────────────────────────────────────────────────────────────
echo "══════════════════════════════════════════════════════"
echo "  == YJIT (mature, production-ready) =="
echo "══════════════════════════════════════════════════════"
echo
if $RUBY --yjit -e "exit" 2>/dev/null; then
  $RUBY --yjit demos/04_zjit_benchmark.rb
else
  echo "  ⚠️  --yjit ไม่รองรับใน Ruby build นี้"
  echo "      ต้องการ Ruby 3.1+ ที่ build พร้อม YJIT"
fi
echo

# ─────────────────────────────────────────────────────────────
# ZJIT — experimental, Ruby 4.0+
# ─────────────────────────────────────────────────────────────
echo "══════════════════════════════════════════════════════"
echo "  == ZJIT (experimental, Ruby 4.0+) =="
echo "══════════════════════════════════════════════════════"
echo
if $RUBY --zjit -e "exit" 2>/dev/null; then
  $RUBY --zjit demos/04_zjit_benchmark.rb
else
  echo "  ⚠️  --zjit ไม่รองรับใน Ruby build นี้ — ข้ามไป"
  echo
  echo "      สาเหตุ:"
  echo "        1. ต้องการ Ruby 4.0+"
  echo "        2. Ruby ต้อง build พร้อม ZJIT support"
  echo "           (อาจต้องมี Rust ≥ 1.85 ตาม build requirement)"
  echo
  echo "      ติดตั้ง Ruby 4.0 ด้วย rbenv:"
  echo "        rbenv install 4.0.0"
  echo "        rbenv local 4.0.0"
  echo
  echo "      หรือใช้ Docker:"
  echo "        docker run --rm -it rubylang/ruby:4.0.0 bash"
fi
echo

echo "══════════════════════════════════════════════════════"
echo "  เสร็จสิ้น! เปรียบเทียบ IPS จากผลข้างบน"
echo
echo "  Interpreter:  baseline"
echo "  YJIT:         ส่วนใหญ่เร็วกว่า Interpreter (mature)"
echo "  ZJIT:         experimental — อาจเร็วกว่า Interpreter"
echo "                แต่ยังไม่ควรสรุปว่าเร็วกว่า YJIT เสมอ"
echo "══════════════════════════════════════════════════════"
