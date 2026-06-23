# ============================================================
# Demo 02 — Ruby Box: Definition Isolation
# วิธีรัน: RUBY_BOX=1 ruby demo/02_ruby_box.rb
#
# ถ้าไม่ได้ set RUBY_BOX=1 จะแสดงว่า Box ยังไม่เปิด
# ============================================================

puts "═══════════════════════════════════════════"
puts "  Ruby Box Demo — Definition Isolation"
puts "  Ruby version: #{RUBY_VERSION}"
puts "  Ruby::Box enabled? #{defined?(Ruby::Box) ? 'YES' : 'NO'}"
puts "═══════════════════════════════════════════"
puts

unless defined?(Ruby::Box)
  puts "  ⚠ ต้องเปิดด้วย: RUBY_BOX=1 ruby demo/02_ruby_box.rb"
  puts "    ถ้าเปิดแล้วยังไม่ได้ อาจเป็นเพราะ Ruby ของคุณยังไม่รองรับ"
  puts
  exit
end

# ─────────────────────────────────────────────
# ปัญหาที่ Ruby Box แก้:
# Monkey patch กระทบทั่วโลก โดยไม่มีทางแยก
# ─────────────────────────────────────────────
puts "── ปัญหา: Monkey Patch รั่วไปทั่ว ──"
puts

class String
  def shout
    upcase + "!!!"
  end
end

puts "  (ฝั่ง main) 'hello'.shout = #{'hello'.shout.inspect}"
puts

# ─────────────────────────────────────────────
# สร้าง Box เพื่อแยก environment
# ─────────────────────────────────────────────
puts "── สร้าง Ruby::Box เพื่อแยก definitions ──"
puts

box = Ruby::Box.new

# eval โค้ดภายใน box — monkey patch ไม่รั่วออกมา
box.eval(<<~RUBY)
  class String
    def whisper
      downcase + "..."
    end

    # patch ใน box ไม่กระทบข้างนอก
    def shout
      upcase + " (from box)"
    end
  end

  BOX_VERSION = "1.0.0-inside-box"
RUBY

puts "  ▸ ภายใน box นิยาม whisper() และ override shout()"
puts

# ─────────────────────────────────────────────
# ตรวจสอบ: patch ใน box ไม่รั่วออกมาข้างนอก
# ─────────────────────────────────────────────
puts "── ตรวจสอบ Isolation ──"
puts

begin
  result = "hello".whisper
  puts "  (ฝั่ง main) 'hello'.whisper = #{result.inspect}"
  puts "  → ⚠ รั่วออกมา! (หากเห็นบรรทัดนี้แสดงว่า box ไม่ทำงาน)"
rescue NoMethodError
  puts "  (ฝั่ง main) 'hello'.whisper → NoMethodError ✅ (ไม่รั่วออกจาก box)"
end

puts "  (ฝั่ง main) 'hello'.shout  = #{'hello'.shout.inspect}"
puts "  → main ยังใช้ shout เดิม (ไม่ถูก override จาก box)"
puts

begin
  puts "  (ฝั่ง main) BOX_VERSION = #{BOX_VERSION.inspect}"
rescue NameError
  puts "  (ฝั่ง main) BOX_VERSION → NameError ✅ (constant ไม่รั่วออกจาก box)"
end
puts

# ─────────────────────────────────────────────
# Use Case: รัน test ที่มี monkey patch โดยไม่กระทบ test อื่น
# ─────────────────────────────────────────────
puts "── Use Case: รัน code แยกในแต่ละ box ──"
puts

box_a = Ruby::Box.new
box_b = Ruby::Box.new

box_a.eval(<<~RUBY)
  class Config
    VERSION = "A"
  end
RUBY

box_b.eval(<<~RUBY)
  class Config
    VERSION = "B"
  end
RUBY

# แต่ละ box มี Config ของตัวเอง แยกอิสระ
puts "  box_a Config::VERSION = #{box_a.eval('Config::VERSION').inspect}"
puts "  box_b Config::VERSION = #{box_b.eval('Config::VERSION').inspect}"
puts

# ─────────────────────────────────────────────
# API ของ Ruby::Box
# ─────────────────────────────────────────────
puts "── Ruby::Box API ──"
puts
puts "  Ruby::Box.new          → สร้าง box ใหม่"
puts "  box.eval(str)          → รัน Ruby string ใน box"
puts "  box.load('file.rb')    → load file ใน box"
puts "  box.require('gem')     → require gem ใน box"
puts "  box.require_relative(p)→ require_relative ใน box"
puts "  box.load_path           → $LOAD_PATH ของ box"
puts "  Ruby::Box.current       → box ปัจจุบัน"
puts "  Ruby::Box.enabled?      → เช็คว่า box feature เปิดอยู่ไหม"
puts

puts "═══════════════════════════════════════════"
puts "  จบ Demo Ruby Box!"
puts "═══════════════════════════════════════════"
