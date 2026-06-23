# ============================================================
# Demo 05 — Ractor::Port (Ruby 4.0)
# วิธีรัน: ruby demo/05_ractor_port.rb
#
# แสดงการใช้ Ractor::Port สื่อสารระหว่าง Ractor
# ============================================================

puts "═══════════════════════════════════════════"
puts "  Ractor::Port Demo"
puts "  Ruby version: #{RUBY_VERSION}"
puts "═══════════════════════════════════════════"
puts

# ─────────────────────────────────────────────
# 1. Basic: ส่งข้อความผ่าน Port
# ─────────────────────────────────────────────
puts "── 1. Basic Port Communication ──"
puts

port = Ractor::Port.new

worker = Ractor.new port do |port|
  msg = port.receive
  port << "Echo: #{msg}"
end

port << "Hello from main!"
response = port.receive
puts "  Main sent:      'Hello from main!'"
puts "  Worker replied: '#{response}'"
puts

# ─────────────────────────────────────────────
# 2. หลาย Port แยก channel
# ─────────────────────────────────────────────
puts "── 2. Multiple Ports ──"
puts

port1 = Ractor::Port.new
port2 = Ractor::Port.new

Ractor.new port1, port2 do |port1, port2|
  port1 << 1
  port2 << 11
  port1 << 2
  port2 << 12
end

2.times { p port1.receive }  # => 1, 2
2.times { p port2.receive }  # => 11, 12
puts

# ─────────────────────────────────────────────
# 3. Parallel computation (Fibonacci แบบ parallel)
# ─────────────────────────────────────────────
puts "── 3. Parallel Fibonacci ──"
puts

def fib(n)
  return n if n <= 1
  fib(n - 1) + fib(n - 2)
end

results_port = Ractor::Port.new

# สร้าง Ractor 4 ตัว แต่ละตัวคำนวณ fib คนละค่า
workers = [35, 37, 33, 36].map do |n|
  Ractor.new results_port, n do |port, n|
    result = fib(n)
    port << [n, result]
  end
end

# รอรับผลลัพธ์ทั้งหมด
results = []
4.times { results << results_port.receive }

results.sort.each do |n, result|
  puts "  fib(#{n}) = #{result}"
end
puts

# ─────────────────────────────────────────────
# 4. Ractor#join และ Ractor#value (เหมือน Thread)
# ─────────────────────────────────────────────
puts "── 4. Ractor#join / Ractor#value ──"
puts

ractor = Ractor.new do
  sleep 0.5
  "Task completed!"
end

ractor.join
puts "  Ractor joined, value = #{ractor.value.inspect}"
puts

# ─────────────────────────────────────────────
# 5. สรุป: เปรียบเทียบ API เก่า vs ใหม่
# ─────────────────────────────────────────────
puts "── 5. เปรียบเทียบ API ──"
puts
puts "  Ruby 3.x (เก่า):                    Ruby 4.0 (ใหม่):"
puts "  ─────────────────────────────       ─────────────────────────────"
puts "  Ractor.new { ... }                   Ractor.new(port) { |port| ... }"
puts "  Ractor.yield(value)                  port << value"
puts "  ractor.take                          port.receive"
puts "  ractor.close_incoming                port.close"
puts "  ractor.close_outgoing                port.close"
puts
puts "  API ใหม่ใช้ง่ายขึ้น คล้าย Channel/Queue มากขึ้น"
puts

puts "═══════════════════════════════════════════"
puts "  จบ Demo Ractor::Port!"
puts "═══════════════════════════════════════════"
