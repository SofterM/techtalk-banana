# ============================================================
# Demo 04 — YJIT vs ZJIT vs Interpreter Benchmark
# วิธีรัน (รันทั้ง 3 แบบแล้วเปรียบเทียบ):
#
#   ruby             demo/04_zjit_benchmark.rb   # Interpreter
#   ruby --yjit      demo/04_zjit_benchmark.rb   # YJIT
#   ruby --zjit      demo/04_zjit_benchmark.rb   # ZJIT
# ============================================================

require "benchmark"

def current_jit
  if defined?(RubyVM::ZJIT) && RubyVM::ZJIT.enabled?
    "ZJIT"
  elsif defined?(RubyVM::YJIT) && RubyVM::YJIT.enabled?
    "YJIT"
  else
    "Interpreter"
  end
end

puts "═══════════════════════════════════════════"
puts "  JIT Comparison Benchmark"
puts "  Ruby version: #{RUBY_VERSION}"
puts "  Active JIT:   #{current_jit}"
puts "═══════════════════════════════════════════"
puts

# ─────────────────────────────────────────────
# ฟังก์ชัน warm-up — เพื่อให้ JIT เริ่ม compile
# ─────────────────────────────────────────────
def warmup(iterations = 10_000)
  iterations.times do
    yield
  end
end

# ─────────────────────────────────────────────
# Benchmark 1: Fibonacci (recursion heavy)
# ─────────────────────────────────────────────
def fib(n)
  return n if n <= 1
  fib(n - 1) + fib(n - 2)
end

puts "── Benchmark 1: Fibonacci(30) ──"
warmup(1000) { fib(10) }

t_fib = Benchmark.realtime { 5.times { fib(30) } }
puts "  fib(30) x 5: #{t_fib.round(4)}s"
puts

# ─────────────────────────────────────────────
# Benchmark 2: Integer math loop
# ─────────────────────────────────────────────
def compute_primes(limit)
  primes = []
  (2..limit).each do |n|
    is_prime = true
    (2..Math.sqrt(n)).each do |d|
      if n % d == 0
        is_prime = false
        break
      end
    end
    primes << n if is_prime
  end
  primes
end

puts "── Benchmark 2: Prime Sieve (limit=10000) ──"
warmup(10) { compute_primes(100) }

t_primes = Benchmark.realtime { 5.times { compute_primes(10_000) } }
primes = compute_primes(10_000)
puts "  Primes found: #{primes.size} (up to 10000)"
puts "  compute_primes(10000) x 5: #{t_primes.round(4)}s"
puts

# ─────────────────────────────────────────────
# Benchmark 3: Object-heavy (Data class)
# ─────────────────────────────────────────────
Point = Data.define(:x, :y, :z)

def process_points(n)
  points = Array.new(n) { |i| Point.new(i, i * 2, i * 3) }
  total = 0
  points.each { |p| total += p.x + p.y + p.z }
  total
end

puts "── Benchmark 3: Object allocation (#{(500_000).to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse} objects) ──"
warmup(1000) { process_points(100) }

t_points = Benchmark.realtime { process_points(500_000) }
puts "  process_points(500000): #{t_points.round(4)}s"
puts

# ─────────────────────────────────────────────
# Benchmark 4: String building (simulating template rendering)
# ─────────────────────────────────────────────
def render_template(items)
  result = String.new(capacity: items.size * 30)
  items.each_with_index do |item, i|
    result << "<li id=\"#{i}\">#{item.upcase}: #{item.length} chars</li>\n"
  end
  result
end

items = Array.new(100) { |i| "item_#{i}_data" }

puts "── Benchmark 4: Template Rendering (100 items x 10000) ──"
warmup(100) { render_template(items) }

t_template = Benchmark.realtime { 10_000.times { render_template(items) } }
puts "  render_template x 10000: #{t_template.round(4)}s"
puts

# ─────────────────────────────────────────────
# Benchmark 5: Mixed workload (ivar read/write + method calls)
# ─────────────────────────────────────────────
class Order
  attr_accessor :id, :amount, :status

  def initialize(id, amount)
    @id = id
    @amount = amount
    @status = :pending
  end

  def total_with_tax
    @amount * 1.07
  end

  def approve!
    @status = :approved
    self
  end
end

def process_orders(n)
  orders = Array.new(n) { |i| Order.new(i, i * 100) }
  total = 0.0
  orders.each do |o|
    o.approve!
    total += o.total_with_tax
  end
  total
end

puts "── Benchmark 5: Order Processing (200k orders) ──"
warmup(100) { process_orders(100) }

t_orders = Benchmark.realtime { process_orders(200_000) }
puts "  process_orders(200000): #{t_orders.round(4)}s"
puts

# ─────────────────────────────────────────────
# Summary
# ─────────────────────────────────────────────
total = t_fib + t_primes + t_points + t_template + t_orders
puts "═══════════════════════════════════════════"
puts "  RESULT SUMMARY"
puts "═══════════════════════════════════════════"
puts "  JIT:           #{current_jit}"
puts "  Total time:    #{total.round(4)}s"
puts
puts "  ┌────────────────────────────────────────────┐"
puts "  │  ลองรันทั้ง 3 แบบแล้วจดเวลาเปรียบเทียบ:        │"
puts "  │                                            │"
puts "  │  ruby             demo/04_zjit_benchmark.rb│"
puts "  │  ruby --yjit      demo/04_zjit_benchmark.rb│"
puts "  │  ruby --zjit      demo/04_zjit_benchmark.rb│"
puts "  └────────────────────────────────────────────┘"
puts
puts "  คาดหวัง:"
puts "    Interpreter > YJIT (YJIT เร็วที่สุด ~1.3-1.7x)"
puts "    ZJIT เร็วกว่า Interpreter แต่ยังช้ากว่า YJIT"
puts "═══════════════════════════════════════════"
