# ============================================================
# Benchmark Runner — สำหรับ generate JSON ให้ frontend
# วิธีใช้:
#   ruby          demo/benchmark_runner.rb > frontend/data.json
#   ruby --yjit   demo/benchmark_runner.rb >> frontend/data.json
#   ruby --zjit   demo/benchmark_runner.rb >> frontend/data.json
# ============================================================

require "benchmark"
require "json"

def current_jit
  if defined?(RubyVM::ZJIT) && RubyVM::ZJIT.enabled?
    "ZJIT"
  elsif defined?(RubyVM::YJIT) && RubyVM::YJIT.enabled?
    "YJIT"
  else
    "Interpreter"
  end
end

# ── 1. Fibonacci ──
def fib(n) = n <= 1 ? n : fib(n - 1) + fib(n - 2)

# ── 2. Object allocation ──
Point = Data.define(:x, :y, :z)
def process_points(n)
  total = 0
  n.times do |i|
    p = Point.new(i, i * 2, i * 3)
    total += p.x + p.y + p.z
  end
  total
end

# ── 3. String building ──
def render_template(items)
  result = +""
  items.each_with_index { |item, i| result << "<li>#{i}: #{item.upcase}</li>\n" }
  result
end

# ── 4. Hash ops ──
def hash_ops(n)
  h = {}
  n.times { |i| h["k#{i % 1000}"] = i }
  1000.times { |i| h["k#{i}"] }
end

# ── 5. Method dispatch ──
class Calc
  def initialize; @v = 0; end
  def add(n); @v + n; end
  def mul(n); @v * n; end
  def reset; @v = 0; end
end

def dispatch_heavy(n)
  c = Calc.new
  n.times { c.add(1).then { c.mul(2) } }
end

# ── Warmup ──
1000.times { fib(10) }
1000.times { process_points(10) }
100.times { render_template(["a", "b"]) }

# ── Run ──
results = {
  jit: current_jit,
  ruby_version: RUBY_VERSION,
  benchmarks: {
    "Fibonacci(30)"   => Benchmark.realtime { 3.times { fib(30) } }.round(4),
    "Object Alloc"    => Benchmark.realtime { process_points(300_000) }.round(4),
    "String Build"    => Benchmark.realtime { 5_000.times { render_template((1..100).map { |i| "item#{i}" }) } }.round(4),
    "Hash Ops"        => Benchmark.realtime { hash_ops(300_000) }.round(4),
    "Method Dispatch" => Benchmark.realtime { dispatch_heavy(500_000) }.round(4),
  }
}

puts JSON.generate(results)
