# ============================================================
# Demo 08 — Benchmark Methodology
#
# วิธีรัน:
#   ruby         demos/08_benchmark_methodology.rb   # Interpreter
#   ruby --yjit  demos/08_benchmark_methodology.rb   # YJIT
#   ruby --zjit  demos/08_benchmark_methodology.rb   # ZJIT
#
# เป้าหมาย:
#   สอนวิธี benchmark Ruby / YJIT / ZJIT ให้ถูกต้อง
#   ไม่ overclaim ผล — benchmark นี้เป็น demo ไม่ใช่ production benchmark
#
# สิ่งที่จะเห็น:
#   1. CPU-bound workload — เห็นผล JIT ชัดใน hot path
#   2. Object-heavy workload — เห็นผลกระทบจาก allocation
#   3. Mixed workload — ใกล้เคียง real app มากขึ้น
# ============================================================

require "benchmark/ips"

# ─────────────────────────────────────────────────────────────
# ตรวจสอบ JIT mode ปัจจุบัน
# ─────────────────────────────────────────────────────────────
def current_jit_mode
  if defined?(RubyVM::ZJIT) && RubyVM::ZJIT.enabled?
    "ZJIT (experimental)"
  elsif defined?(RubyVM::YJIT) && RubyVM::YJIT.enabled?
    "YJIT"
  else
    "Interpreter (no JIT)"
  end
end

puts "═══════════════════════════════════════════════════════"
puts "  Demo 08 — Benchmark Methodology"
puts "  Ruby version:  #{RUBY_VERSION}"
puts "  JIT mode:      #{current_jit_mode}"
puts "═══════════════════════════════════════════════════════"
puts
puts "  ⚠️  PENTING: benchmark นี้เป็น demo เพื่อสอน concept"
puts "      ผลจริงใน production ต้องวัดกับ workload จริงของ application"
puts

# ─────────────────────────────────────────────────────────────
# อธิบาย warmup
# ─────────────────────────────────────────────────────────────
puts "── ทำไม Benchmark ต้องมี Warmup? ──"
puts
puts "  JIT (YJIT/ZJIT) ต้องรอสังเกตว่า code path ไหนรันบ่อย"
puts "  จึงจะ compile เป็น machine code"
puts "  ถ้าไม่มี warmup → วัดช่วงที่ JIT ยังไม่ทำงาน → ผลเพี้ยน"
puts
puts "  benchmark-ips config:"
puts "    warmup: 2  → รัน 2 วินาทีก่อนวัด (ให้ JIT เรียนรู้)"
puts "    time:   5  → วัดจริง 5 วินาที"
puts

# ─────────────────────────────────────────────────────────────
# Workload 1: CPU-bound — hot path ที่คำนวณซ้ำๆ
# เหมาะสำหรับดูผล JIT อย่างชัดเจน
# ─────────────────────────────────────────────────────────────
puts "── Workload 1: CPU-bound (Hot Path) ──"
puts "   ดู JIT: computation ซ้ำๆ เป็น hot path ที่ JIT ชอบ"
puts "   (warmup 2 วินาที / วัด 5 วินาที)"
puts

# คำนวณคะแนน user แบบ CPU-bound
UserScore = Data.define(:base, :multiplier, :bonus_active)

def calc_score(u)
  score = u.base * u.multiplier
  score += score * 0.1 if u.bonus_active
  score.round(2)
end

def run_cpu_workload(users)
  total = 0.0
  users.each { |u| total += calc_score(u) }
  total
end

CPU_USERS = Array.new(5_000) { |i|
  UserScore.new(
    base:         (i % 100) + 1,
    multiplier:   1.0 + (i % 5) * 0.5,
    bonus_active: i.even?
  )
}.freeze

Benchmark.ips do |x|
  x.config(warmup: 2, time: 5)
  x.report("CPU-bound: calc_score(5k users)") { run_cpu_workload(CPU_USERS) }
  x.compare!
end

puts

# ─────────────────────────────────────────────────────────────
# Workload 2: Object-heavy — allocation มาก
# JIT อาจช่วยน้อยกว่า — bottleneck อยู่ที่ GC/allocator
# ─────────────────────────────────────────────────────────────
puts "── Workload 2: Object-heavy (Allocation) ──"
puts "   ดู allocation: JIT อาจช่วยน้อยกว่า — GC เป็น bottleneck มากกว่า"
puts "   (warmup 2 วินาที / วัด 5 วินาที)"
puts

def run_object_workload(n)
  results = []
  n.times do |i|
    h = { id: i, name: "user_#{i}", score: i * 1.5, tags: ["a", "b", "c"] }
    results << h[:score] if h[:id].even?
  end
  results.sum
end

Benchmark.ips do |x|
  x.config(warmup: 2, time: 5)
  x.report("Object-heavy: build+filter #{3_000} hashes") { run_object_workload(3_000) }
  x.compare!
end

puts

# ─────────────────────────────────────────────────────────────
# Workload 3: Mixed — ใกล้เคียง real app
# ─────────────────────────────────────────────────────────────
puts "── Workload 3: Mixed (String + Computation) ──"
puts "   ใกล้เคียงงานจริงมากขึ้น: string building + computation"
puts "   (warmup 2 วินาที / วัด 5 วินาที)"
puts

def render_item(id, name, score)
  formatted_score = score.round(2)
  "[#{id.to_s.rjust(4, '0')}] #{name.upcase}: #{formatted_score}"
end

def run_mixed_workload(n)
  lines = []
  n.times do |i|
    lines << render_item(i, "item_#{i % 50}", (i * 3.14) % 999)
  end
  lines.join("\n").length
end

Benchmark.ips do |x|
  x.config(warmup: 2, time: 5)
  x.report("Mixed: render #{2_000} items") { run_mixed_workload(2_000) }
  x.compare!
end

puts

# ─────────────────────────────────────────────────────────────
# สรุปและข้อแนะนำ
# ─────────────────────────────────────────────────────────────
puts "═══════════════════════════════════════════════════════"
puts "  สรุป Benchmark Methodology"
puts "═══════════════════════════════════════════════════════"
puts
puts "  Mode ที่รันอยู่: #{current_jit_mode}"
puts
puts "  รัน 3 แบบแล้วเปรียบเทียบ IPS:"
puts "    ruby         demos/08_benchmark_methodology.rb   # baseline"
puts "    ruby --yjit  demos/08_benchmark_methodology.rb   # YJIT"
puts "    ruby --zjit  demos/08_benchmark_methodology.rb   # ZJIT"
puts
puts "  สิ่งที่ควรสังเกต:"
puts "  ┌─────────────────────────────────────────────────────┐"
puts "  │  Workload 1 (CPU-bound):  JIT น่าจะช่วยได้ชัดกว่า    │"
puts "  │  Workload 2 (Allocation): JIT อาจช่วยน้อยกว่า       │"
puts "  │  Workload 3 (Mixed):      ผลขึ้นกับสัดส่วน CPU vs GC │"
puts "  └─────────────────────────────────────────────────────┘"
puts
puts "  ข้อสรุปสำคัญ:"
puts "  - JIT ไม่ได้ทำให้ทุก workload เร็วขึ้นเท่ากัน"
puts "  - CPU-bound hot path → JIT ได้ผลดีที่สุด"
puts "  - Allocation heavy → GC มีผลมากกว่า JIT"
puts "  - ต้องวัดกับ workload จริงของ application"
puts "  - benchmark นี้เป็น demo ไม่ใช่ production benchmark"
puts "═══════════════════════════════════════════════════════"
