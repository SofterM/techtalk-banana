# ============================================================
# Demo 07 — Ractor: Parallel Execution ใน Ruby
#
# วิธีรัน:
#   ruby demos/07_ractor_demo.rb
#
# หัวข้อที่ demo:
#   1. Ractor ทำงาน parallel จริง (ไม่มี GVL lock)
#   2. Ractor สื่อสารผ่าน Ractor::Port (API ใหม่ใน Ruby 4)
#   3. Shareable object — ข้อจำกัดที่ต้องระวัง
#   4. Ractor#join และ Ractor#value (API ใหม่ใน Ruby 4)
#   5. เปรียบเทียบ API เก่า (Ruby 3.x) vs ใหม่ (Ruby 4.0)
#
# ข้อควรระวัง:
#   - Ractor มี constraint เรื่อง shareable object
#   - ไม่ใช่ Thread — ใช้งานยากกว่า แต่ทำ parallel ได้จริง
#   - Ruby 4.0 ปรับปรุง API และลด contention บางส่วน
# ============================================================

puts "═══════════════════════════════════════════════════════"
puts "  Demo 07 — Ractor: Parallel Execution"
puts "  Ruby version: #{RUBY_VERSION}"
puts "  Ractor available? #{defined?(Ractor) ? 'YES ✅' : 'NO ❌'}"
puts "═══════════════════════════════════════════════════════"
puts

unless defined?(Ractor)
  puts "⚠️  Ractor ไม่พร้อมใช้งาน"
  puts "   ต้องการ Ruby 3.0+ (Ractor เพิ่มเข้ามาใน Ruby 3.0)"
  puts "   Ruby ปัจจุบัน: #{RUBY_VERSION}"
  exit 0
end

# ─────────────────────────────────────────────────────────────
# 1. Ractor ทำงาน parallel — ตัวอย่างง่ายๆ
#    Ractor ทำงานบน OS thread แยกกัน ไม่มี GVL block
# ─────────────────────────────────────────────────────────────
puts "── 1. Ractor พื้นฐาน — Sum Parallel ──"
puts

begin
  # Ractor 1: sum เลข 1..5000
  r1 = Ractor.new do
    sum = 0
    (1..5_000).each { |i| sum += i }
    sum
  end

  # Ractor 2: sum เลข 5001..10000
  r2 = Ractor.new do
    sum = 0
    (5_001..10_000).each { |i| sum += i }
    sum
  end

  # รับผลลัพธ์ (Ractor.take สำหรับ Ruby 3.x / .value สำหรับ Ruby 4)
  result1 = r1.value rescue r1.take
  result2 = r2.value rescue r2.take

  puts "   Ractor 1: sum(1..5000)      = #{result1}"
  puts "   Ractor 2: sum(5001..10000)  = #{result2}"
  puts "   Total:                       = #{result1 + result2}"
  puts "   Expected (1..10000):         = #{(1..10_000).sum}"
  puts
  puts "   → ทั้งสอง Ractor ทำงาน parallel บน OS thread แยกกัน ✅"
rescue => e
  puts "   ❌ #{e.class}: #{e.message}"
end

puts

# ─────────────────────────────────────────────────────────────
# 2. Ractor::Port — API ใหม่ใน Ruby 4
#    เหมือน Channel ใน Go หรือ CSP
# ─────────────────────────────────────────────────────────────
puts "── 2. Ractor::Port — Channel API ใหม่ ──"
puts

begin
  if defined?(Ractor::Port)
    port = Ractor::Port.new

    # Worker รับงานผ่าน port และส่งผลกลับ
    worker = Ractor.new(port) do |p|
      numbers = p.receive
      total   = numbers.sum
      p << total
    end

    # ส่งข้อมูลให้ worker
    data = (1..100).to_a
    port << data
    result = port.receive

    puts "   port = Ractor::Port.new"
    puts "   ส่ง array 1..100 ผ่าน port"
    puts "   Worker รับ → คำนวณ sum → ส่งกลับ"
    puts "   ผลลัพธ์: #{result}"
    puts
    puts "   → Ractor::Port ใช้งานง่ายกว่า Ractor.yield / Ractor.take เดิม"
  else
    puts "   Ractor::Port ยังไม่มีใน Ruby #{RUBY_VERSION}"
    puts "   (Ractor::Port เพิ่มเข้ามาใน Ruby 4.0)"
    puts
    puts "   API ใน Ruby 4.0:"
    puts "   port = Ractor::Port.new"
    puts "   Ractor.new(port) { |p| p << p.receive.sum }"
    puts "   port << (1..100).to_a"
    puts "   result = port.receive"
  end
rescue => e
  puts "   ❌ #{e.class}: #{e.message}"
end

puts

# ─────────────────────────────────────────────────────────────
# 3. Ractor#join (Ruby 4 API ใหม่)
#    รอ Ractor เสร็จแล้วค่อยดำเนินการต่อ
# ─────────────────────────────────────────────────────────────
puts "── 3. Ractor#join และ Ractor#value ──"
puts

begin
  r = Ractor.new do
    # จำลองงาน CPU-bound
    total = 0
    100_000.times { |i| total += i }
    total
  end

  # join รอให้ Ractor เสร็จก่อน
  r.join rescue nil  # join อาจไม่มีใน Ruby < 4

  val = begin
    r.value  # Ruby 4 API
  rescue NoMethodError
    r.take   # Ruby 3.x fallback
  end

  puts "   Ractor คำนวณ sum(0..99999)"
  puts "   r.join   → รอให้ Ractor เสร็จก่อน (เหมือน Thread#join)"
  puts "   r.value  → ดึงผลลัพธ์"
  puts "   Result:  #{val}"
  puts
  puts "   → เหมือน Thread#join / Thread#value แต่ทำงาน parallel จริง"
rescue => e
  puts "   ❌ #{e.class}: #{e.message}"
end

puts

# ─────────────────────────────────────────────────────────────
# 4. Shareable Object — ข้อจำกัดที่ต้องเข้าใจ
# ─────────────────────────────────────────────────────────────
puts "── 4. Shareable Object — ข้อจำกัดของ Ractor ──"
puts
puts "   Ractor มี constraint: object ที่ส่งระหว่าง Ractor ต้อง shareable"
puts "   ไม่งั้นจะถูก copy หรือ raise Ractor::IsolationError"
puts

# Frozen object เป็น shareable
SHARED_CONFIG = { timeout: 30, retries: 3 }.freeze

puts "   SHARED_CONFIG = #{ SHARED_CONFIG.inspect}.freeze"
puts "   Ractor.make_shareable(obj) — ทำให้ object เป็น shareable"
puts
puts "   shareable types:"
puts "   - Frozen objects (.freeze)"
puts "   - Immutable literals (Integer, Float, Symbol, true, false, nil)"
puts "   - Data.define (immutable value object)"
puts

begin
  r = Ractor.new(SHARED_CONFIG) do |config|
    "timeout=#{config[:timeout]} retries=#{config[:retries]}"
  end

  result = begin
    r.value
  rescue NoMethodError
    r.take
  end

  puts "   ส่ง frozen hash ไปยัง Ractor"
  puts "   result = #{result.inspect} ✅"
rescue => e
  puts "   #{e.class}: #{e.message}"
end

puts

# ─────────────────────────────────────────────────────────────
# 5. เปรียบเทียบ API
# ─────────────────────────────────────────────────────────────
puts "── 5. เปรียบเทียบ API Ruby 3.x vs Ruby 4.0 ──"
puts
puts "   Ruby 3.x                              Ruby 4.0"
puts "   ─────────────────────────────────     ────────────────────────────────"
puts "   Ractor.new { ... }                    Ractor.new(port) { |port| ... }"
puts "   Ractor.yield(value)                   port << value"
puts "   ractor.take                           port.receive"
puts "   ractor.close_incoming                 port.close"
puts "   ractor.close_outgoing                 port.close"
puts "   (ไม่มี join/value)                   ractor.join + ractor.value"
puts
puts "   → API ใหม่ใช้งานง่ายขึ้น คล้าย Channel/Queue มากขึ้น"
puts "   → ใกล้หลุด 'experimental' ในรุ่นถัดไป"
puts

puts "═══════════════════════════════════════════════════════"
puts "  สรุป:"
puts "  ✅ Ractor ทำงาน parallel จริง — ไม่มี GVL"
puts "  ✅ Ractor::Port (Ruby 4) ใช้งานง่ายกว่าแบบเดิม"
puts "  ⚠️  ต้องระวัง shareable object constraint"
puts "  ⚠️  Ractor ซับซ้อนกว่า Thread — ต้องออกแบบ carefully"
puts "  💡 เหมาะกับงาน CPU-bound ที่ต้องการ true parallelism"
puts "═══════════════════════════════════════════════════════"
