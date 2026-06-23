# ============================================================
# Demo 01 — Ruby Box: Constant Isolation (แยก constant ไม่ให้ชน)
#
# วิธีรัน:
#   RUBY_BOX=1 ruby demos/01_ruby_box_constants.rb
#
# หมายเหตุ:
#   ต้องใส่ RUBY_BOX=1 ตั้งแต่เริ่ม process
#   ถ้าไม่ใส่ หรือ Ruby version ไม่รองรับ จะแสดงข้อความแนะนำ
# ============================================================

puts "═══════════════════════════════════════════════════════"
puts "  Demo 01 — Ruby Box: Constant Isolation"
puts "  Ruby version: #{RUBY_VERSION}"
puts "  Ruby::Box available? #{defined?(Ruby::Box) ? 'YES ✅' : 'NO ❌'}"
puts "═══════════════════════════════════════════════════════"
puts

# ─────────────────────────────────────────────────────────────
# ตรวจสอบว่า Ruby::Box พร้อมใช้งาน
# ─────────────────────────────────────────────────────────────
unless defined?(Ruby::Box)
  puts "⚠️  Ruby::Box ไม่พร้อมใช้งาน"
  puts
  puts "  สาเหตุที่เป็นไปได้:"
  puts "    1. ลืมใส่ RUBY_BOX=1 → ลองรัน:"
  puts "         RUBY_BOX=1 ruby demos/01_ruby_box_constants.rb"
  puts
  puts "    2. Ruby version ไม่รองรับ (ต้องการ Ruby 4.0+)"
  puts "       Ruby ปัจจุบัน: #{RUBY_VERSION}"
  puts "       ลองติดตั้ง Ruby 4.0.0 ด้วย rbenv หรือ asdf"
  puts
  puts "  ดูตัวอย่าง code ด้านล่างนี้เพื่อทำความเข้าใจ concept:"
  puts
  puts "  ──── ตัวอย่าง code ที่จะรัน (ถ้า Ruby Box พร้อม) ────"
  puts "   APP_NAME = 'Main Ruby App'     # ใน main scope"
  puts
  puts "   box = Ruby::Box.new"
  puts "   box.eval(<<~RUBY)"
  puts "     APP_NAME = 'Inside Ruby Box' # ใน box — ไม่ชนกัน!"
  puts "     class Greeting"
  puts "       def self.message = \"Hello from \\#{APP_NAME}\""
  puts "     end"
  puts "   RUBY"
  puts
  puts "   puts APP_NAME          # => 'Main Ruby App'"
  puts "   puts box::APP_NAME     # => 'Inside Ruby Box'"
  puts "   puts box::Greeting.message # => 'Hello from Inside Ruby Box'"
  puts "  ────────────────────────────────────────────────────"
  puts
  exit 0
end

# ─────────────────────────────────────────────────────────────
# สร้าง constant ใน main scope
# ─────────────────────────────────────────────────────────────
APP_NAME = "Main Ruby App"

puts "── ขั้นตอนที่ 1: กำหนด APP_NAME ใน main scope ──"
puts "   APP_NAME = #{APP_NAME.inspect}"
puts

# ─────────────────────────────────────────────────────────────
# สร้าง Ruby::Box และ define constant + class ภายใน box
# ─────────────────────────────────────────────────────────────
puts "── ขั้นตอนที่ 2: สร้าง Ruby::Box และ define ทุกอย่างภายใน box ──"
puts

begin
  box = Ruby::Box.new

  box.eval(<<~RUBY)
    # constant ใน box — แยกจาก main scope
    APP_NAME = "Inside Ruby Box"

    # class ใน box — resolve constant จาก box (ไม่ใช่ main)
    class Greeting
      def self.message
        "Hello from \#{APP_NAME}"
      end
    end
  RUBY

  puts "   สร้าง box สำเร็จ ✅"
  puts "   define APP_NAME และ class Greeting ใน box แล้ว"
  puts

  # ─────────────────────────────────────────────────────────────
  # ตรวจสอบ: constant ไม่ชนกัน
  # ─────────────────────────────────────────────────────────────
  puts "── ขั้นตอนที่ 3: เปรียบเทียบ constant จาก main vs box ──"
  puts
  puts "   main APP_NAME        = #{APP_NAME.inspect}"
  puts "   box::APP_NAME        = #{box::APP_NAME.inspect}"
  puts
  puts "   → สังเกตว่า APP_NAME ใน main และใน box ต่างกัน ✅"
  puts "   → ไม่มี NameError หรือ warning เพราะ Ruby Box แยก namespace"
  puts

  # ─────────────────────────────────────────────────────────────
  # class ใน box resolve constant จาก box ไม่ใช่ main
  # ─────────────────────────────────────────────────────────────
  puts "── ขั้นตอนที่ 4: class ใน box resolve constant จาก box ──"
  puts
  puts "   box::Greeting.message = #{box::Greeting.message.inspect}"
  puts
  puts "   → class Greeting อยู่ใน box → เห็น APP_NAME ของ box ✅"
  puts

  # ─────────────────────────────────────────────────────────────
  # ยืนยันว่า class ใน box ไม่รั่วออกมา main
  # ─────────────────────────────────────────────────────────────
  puts "── ขั้นตอนที่ 5: ยืนยัน class Greeting ไม่รั่วออกมา main scope ──"
  puts
  begin
    Greeting.message
    puts "   ⚠️  Greeting เห็นได้จาก main scope (ไม่ควรเกิด)"
  rescue NameError
    puts "   NameError ✅ — class Greeting ไม่รั่วออกจาก box"
    puts "   (ไม่มี Greeting ใน main scope)"
  end
  puts

rescue => e
  puts "   ❌ เกิดข้อผิดพลาด: #{e.class}: #{e.message}"
  puts
  puts "   สาเหตุที่เป็นไปได้:"
  puts "     - Ruby Box API อาจเปลี่ยนแปลงใน version นี้"
  puts "     - ลองตรวจสอบ Ruby::Box.enabled? ก่อนใช้"
  puts "     Ruby version: #{RUBY_VERSION}"
end

puts "═══════════════════════════════════════════════════════"
puts "  สรุป: Ruby Box แยก constant/class ออกจาก main scope"
puts "  main กับ box มี namespace เป็นของตัวเอง"
puts "  class ที่ define ใน box จะ resolve constant จาก box"
puts "  นี่คือ concept ของ isolation ใน Ruby Box"
puts "═══════════════════════════════════════════════════════"
