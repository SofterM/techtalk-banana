# ============================================================
# Demo 03 — YJIT vs Interpreter Benchmark
# วิธีรัน:
#   ruby demo/03_yjit_benchmark.rb              # Interpreter
#   ruby --yjit demo/03_yjit_benchmark.rb       # YJIT
#
# ลองรันทั้งสองแบบแล้วเปรียบเทียบเวลา
# ============================================================

require "benchmark"

def yjit_enabled?
  defined?(RubyVM::YJIT) && RubyVM::YJIT.enabled?
end

puts "═══════════════════════════════════════════"
puts "  YJIT Benchmark"
puts "  Ruby version: #{RUBY_VERSION}"
puts "  YJIT enabled: #{yjit_enabled? ? 'YES ✅' : 'NO (Interpreter)'}"
puts "═══════════════════════════════════════════"
puts

# ─────────────────────────────────────────────
# Benchmark 1: Method dispatch หนัก
# ─────────────────────────────────────────────
puts "── Benchmark 1: Heavy Method Dispatch ──"

class Calculator
  def initialize
    @cache = {}
  end

  def fib(n)
    return n if n <= 1
    @cache[n] ||= fib(n - 1) + fib(n - 2)
  end

  def sum_range(n)
    (1..n).sum
  end

  def factorial(n)
    (1..n).reduce(1, :*)
  end
end

calc = Calculator.new
N = 500_000

time1 = Benchmark.realtime do
  N.times { calc.fib(20) }
end
puts "  fib(20) x #{N} times:  #{time1.round(3)}s"

# ─────────────────────────────────────────────
# Benchmark 2: Object allocation หนัก
# ─────────────────────────────────────────────
puts
puts "── Benchmark 2: Object Allocation ──"

Point = Data.define(:x, :y) do
  def distance(other)
    dx = x - other.x
    dy = y - other.y
    Math.sqrt(dx * dx + dy * dy)
  end
end

M = 1_000_000

time2 = Benchmark.realtime do
  M.times do |i|
    p1 = Point.new(i, i + 1)
    p2 = Point.new(i + 2, i + 3)
    p1.distance(p2)
  end
end
puts "  Point allocation + distance x #{M}: #{time2.round(3)}s"

# ─────────────────────────────────────────────
# Benchmark 3: String manipulation
# ─────────────────────────────────────────────
puts
puts "── Benchmark 3: String Manipulation ──"

S = 500_000

time3 = Benchmark.realtime do
  S.times do |i|
    s = "item-#{i}"
    s = s.upcase
    s = s.reverse
    s = s.gsub("ITEM", "PRODUCT")
    s.length
  end
end
puts "  String ops x #{S}: #{time3.round(3)}s"

# ─────────────────────────────────────────────
# Benchmark 4: Hash operations
# ─────────────────────────────────────────────
puts
puts "── Benchmark 4: Hash Operations ──"

H = 500_000

time4 = Benchmark.realtime do
  h = {}
  H.times do |i|
    h["key_#{i % 1000}"] = i
  end
  1000.times { |i| h["key_#{i}"] }
end
puts "  Hash read/write x #{H}: #{time4.round(3)}s"

# ─────────────────────────────────────────────
# Summary
# ─────────────────────────────────────────────
total = time1 + time2 + time3 + time4
puts
puts "── Summary ──"
puts "  Total time:   #{total.round(3)}s"
puts "  JIT:          #{yjit_enabled? ? 'YJIT' : 'Interpreter'}"
puts

if yjit_enabled?
  stats = RubyVM::YJIT.runtime_stats rescue {}
  if stats && stats[:compiled_iseq_count]
    puts "  YJIT Stats:"
    puts "    Compiled ISeqs:       #{stats[:compiled_iseq_count]}"
    puts "    Side exits:           #{stats[:side_exit_count]}" if stats[:side_exit_count]
    puts "    Invalidations:        #{stats[:invalidate_count]}" if stats[:invalidate_count]
  end
end

puts
puts "═══════════════════════════════════════════"
puts "  ลองรันทั้งสองแบบแล้วเปรียบเทียบ:"
puts "    ruby      demo/03_yjit_benchmark.rb"
puts "    ruby --yjit demo/03_yjit_benchmark.rb"
puts "═══════════════════════════════════════════"
