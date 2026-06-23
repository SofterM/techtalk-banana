# ============================================================
# Demo 03 — YJIT Benchmark
#
# วิธีรัน:
#   ruby         demos/03_yjit_benchmark.rb   # Interpreter (baseline)
#   ruby --yjit  demos/03_yjit_benchmark.rb   # YJIT
#
# เปรียบเทียบเวลาที่ได้จากทั้ง 2 แบบ
#
# ข้อควรระวัง:
#   - YJIT ต้องมี warmup จึงจะเห็นผลชัด
#   - ผลลัพธ์ขึ้นอยู่กับ workload, CPU, OS และ Ruby build
#   - benchmark นี้เป็น demo เพื่อดู concept ไม่ใช่ production benchmark
# ============================================================

require "benchmark/ips"

# ─────────────────────────────────────────────────────────────
# ตรวจสอบ JIT mode ปัจจุบัน
# ─────────────────────────────────────────────────────────────
def yjit_enabled?
  defined?(RubyVM::YJIT) && RubyVM::YJIT.enabled?
end

def current_mode
  if yjit_enabled?
    "YJIT ✅"
  elsif defined?(RubyVM::YJIT)
    "Interpreter (YJIT มีแต่ไม่ได้เปิด — ลองรัน: ruby --yjit demos/03_yjit_benchmark.rb)"
  else
    "Interpreter (Ruby build นี้ไม่มี YJIT)"
  end
end

puts "═══════════════════════════════════════════════════════"
puts "  Demo 03 — YJIT Benchmark"
puts "  Ruby version: #{RUBY_VERSION}"
puts "  Mode:         #{current_mode}"
puts "═══════════════════════════════════════════════════════"
puts

# ─────────────────────────────────────────────────────────────
# Workload: คำนวณคะแนน user
# เป็น workload แบบ CPU-bound ที่มี hot path ชัดเจน
# เหมาะกับการสังเกตผลของ YJIT
# ─────────────────────────────────────────────────────────────
User = Data.define(:id, :score, :level, :active)

def calc_user_score(user)
  base = user.score * 1.5
  bonus = user.active ? base * 0.1 : 0
  multiplier = case user.level
               when :gold   then 2.0
               when :silver then 1.5
               when :bronze then 1.2
               else              1.0
               end
  (base + bonus) * multiplier
end

def process_users(users)
  total = 0.0
  users.each { |u| total += calc_user_score(u) }
  total
end

# สร้างข้อมูล users สำหรับ benchmark
LEVELS = %i[gold silver bronze standard].freeze
USERS  = Array.new(10_000) do |i|
  User.new(
    id:     i,
    score:  rand(1000),
    level:  LEVELS[i % 4],
    active: i.even?
  )
end

puts "── Benchmark: คำนวณคะแนน #{USERS.size.to_s.reverse.gsub(/(\d{3})/, '\\1,').reverse.delete_prefix(',')} users ──"
puts
puts "   (warmup 2 วินาที / วัด 5 วินาที)"
puts

Benchmark.ips do |x|
  x.config(warmup: 2, time: 5)

  x.report("process_users(10k)") do
    process_users(USERS)
  end

  x.compare!
end

puts

# ─────────────────────────────────────────────────────────────
# แสดง YJIT stats (ถ้าเปิด YJIT)
# ─────────────────────────────────────────────────────────────
if yjit_enabled?
  puts "── YJIT Runtime Stats ──"
  puts

  begin
    stats = RubyVM::YJIT.runtime_stats
    if stats && stats[:compiled_iseq_count]
      puts "   Compiled ISeqs:  #{stats[:compiled_iseq_count]}"
      puts "   Side exits:      #{stats[:side_exit_count]}"     if stats[:side_exit_count]
      puts "   Invalidations:   #{stats[:invalidate_count]}"    if stats[:invalidate_count]
      puts "   Code region:     #{stats[:code_region_size]} bytes" if stats[:code_region_size]
    else
      puts "   (stats ไม่พร้อมใช้ใน build นี้)"
    end
  rescue => e
    puts "   (ดึง stats ไม่ได้: #{e.message})"
  end
  puts
end

puts "═══════════════════════════════════════════════════════"
puts "  ลองรันทั้งสองแบบแล้วเปรียบเทียบ IPS:"
puts "    ruby         demos/03_yjit_benchmark.rb    # Interpreter"
puts "    ruby --yjit  demos/03_yjit_benchmark.rb    # YJIT"
puts
puts "  IPS สูงกว่า = เร็วกว่า"
puts "  YJIT มักจะให้ผลดีกับ workload แบบ hot loop เช่นนี้"
puts "═══════════════════════════════════════════════════════"
