# ============================================================
# Demo 04 — เปรียบเทียบ Interpreter / YJIT / ZJIT
#
# วิธีรัน (รันทั้ง 3 แบบแล้วเปรียบเทียบ):
#   ruby             demos/04_zjit_benchmark.rb   # Interpreter (baseline)
#   ruby --yjit      demos/04_zjit_benchmark.rb   # YJIT (mature, production-ready)
#   ruby --zjit      demos/04_zjit_benchmark.rb   # ZJIT (experimental, Ruby 4+)
#
# ข้อควรระวัง:
#   - Interpreter คือ baseline
#   - YJIT คือ JIT ที่ mature กว่าและเหมาะกับ production
#   - ZJIT คือ JIT ใหม่ใน Ruby 4 ที่ยัง experimental
#   - ตอนนี้ยังไม่ควรสรุปว่า ZJIT เร็วกว่า YJIT เสมอ
#   - ถ้า --zjit error อาจเป็นเพราะ Ruby build ไม่รองรับ ZJIT
# ============================================================

require "benchmark/ips"

# ─────────────────────────────────────────────────────────────
# ตรวจสอบ JIT mode ปัจจุบัน
# ─────────────────────────────────────────────────────────────
def current_jit
  if defined?(RubyVM::ZJIT) && RubyVM::ZJIT.enabled?
    "ZJIT (experimental)"
  elsif defined?(RubyVM::YJIT) && RubyVM::YJIT.enabled?
    "YJIT"
  else
    "Interpreter"
  end
end

def zjit_available?
  defined?(RubyVM::ZJIT)
end

def yjit_available?
  defined?(RubyVM::YJIT)
end

puts "═══════════════════════════════════════════════════════"
puts "  Demo 04 — JIT Comparison Benchmark"
puts "  Ruby version:  #{RUBY_VERSION}"
puts "  Active mode:   #{current_jit}"
puts "  YJIT support:  #{yjit_available? ? 'YES' : 'NO'}"
puts "  ZJIT support:  #{zjit_available? ? 'YES (experimental)' : 'NO (ต้อง Ruby 4.0+ build พิเศษ)'}"
puts "═══════════════════════════════════════════════════════"
puts

# ─────────────────────────────────────────────────────────────
# Workload 1: Fibonacci — recursion heavy
# เหมาะสำหรับดู method dispatch และ recursive call optimization
# ─────────────────────────────────────────────────────────────
def fib(n)
  return n if n <= 1
  fib(n - 1) + fib(n - 2)
end

puts "── Benchmark 1: Fibonacci(28) — Recursive Method Dispatch ──"
puts "   (warmup 2 วินาที / วัด 5 วินาที)"
puts

Benchmark.ips do |x|
  x.config(warmup: 2, time: 5)
  x.report("fib(28)") { fib(28) }
  x.compare!
end

puts

# ─────────────────────────────────────────────────────────────
# Workload 2: Integer computation — arithmetic loop
# เหมาะสำหรับดู integer arithmetic และ loop optimization
# ─────────────────────────────────────────────────────────────
def sum_of_squares(n)
  total = 0
  n.times { |i| total += i * i }
  total
end

puts "── Benchmark 2: Sum of Squares — Integer Arithmetic Loop ──"
puts "   (warmup 2 วินาที / วัด 5 วินาที)"
puts

Benchmark.ips do |x|
  x.config(warmup: 2, time: 5)
  x.report("sum_of_squares(100_000)") { sum_of_squares(100_000) }
  x.compare!
end

puts

# ─────────────────────────────────────────────────────────────
# Workload 3: Object-heavy — Data class allocation
# เหมาะสำหรับดูผลกระทบจาก object allocation
# ─────────────────────────────────────────────────────────────
Order = Data.define(:id, :amount, :status)

def process_orders(n)
  orders = Array.new(n) { |i| Order.new(id: i, amount: i * 99.5, status: :pending) }
  total  = 0.0
  orders.each { |o| total += o.amount }
  total
end

puts "── Benchmark 3: Order Processing — Object Allocation ──"
puts "   (warmup 2 วินาที / วัด 5 วินาที)"
puts

Benchmark.ips do |x|
  x.config(warmup: 2, time: 5)
  x.report("process_orders(5_000)") { process_orders(5_000) }
  x.compare!
end

puts

# ─────────────────────────────────────────────────────────────
# สรุปและคำแนะนำ
# ─────────────────────────────────────────────────────────────
puts "═══════════════════════════════════════════════════════"
puts "  สรุป (mode ปัจจุบัน: #{current_jit})"
puts
puts "  เปรียบเทียบโดยรัน 3 แบบแล้วดู IPS:"
puts
puts "  ruby             demos/04_zjit_benchmark.rb   # Interpreter"
puts "  ruby --yjit      demos/04_zjit_benchmark.rb   # YJIT"
puts "  ruby --zjit      demos/04_zjit_benchmark.rb   # ZJIT"
puts
puts "  ─────────────────────────────────────────────"
puts "  Interpreter  baseline — ไม่มี JIT"
puts "  YJIT         mature, production-ready, ส่วนใหญ่เร็วกว่า interpreter"
puts "  ZJIT         experimental ใน Ruby 4.0"
puts "               อาจเร็วกว่า interpreter แต่ยังไม่ควรสรุปว่าเร็วกว่า YJIT"
puts "  ─────────────────────────────────────────────"
puts
puts "  ⚠️  ถ้า --zjit error: Ruby build ของคุณอาจไม่รองรับ ZJIT"
puts "      ต้องการ Ruby 4.0+ ที่ build พร้อม ZJIT support"
puts "═══════════════════════════════════════════════════════"
