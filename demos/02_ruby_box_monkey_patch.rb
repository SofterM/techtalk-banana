# ============================================================
# Demo 02 — Ruby Box: Monkey Patch Isolation (patch ไม่รั่วออกมา)
#
# วิธีรัน:
#   RUBY_BOX=1 ruby demos/02_ruby_box_monkey_patch.rb
#
# concept หลัก:
#   Ruby ปกติ: monkey patch core class มีผลทั่วทั้ง process
#   Ruby Box:  patch ที่ define ใน box อยู่แค่ใน box
#
# ข้อควรระวัง:
#   - Ruby Box ยัง experimental
#   - Ruby Box ไม่ใช่ security sandbox
#   - native extension บางตัวอาจมีปัญหาร่วมกับ Ruby Box
# ============================================================

puts "═══════════════════════════════════════════════════════"
puts "  Demo 02 — Ruby Box: Monkey Patch Isolation"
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
  puts "         RUBY_BOX=1 ruby demos/02_ruby_box_monkey_patch.rb"
  puts
  puts "    2. Ruby version ไม่รองรับ (ต้องการ Ruby 4.0+)"
  puts "       Ruby ปัจจุบัน: #{RUBY_VERSION}"
  puts
  puts "  ──── ปัญหาของ Monkey Patch แบบ global ────"
  puts "   Ruby ปกติ: ถ้าเพิ่ม method ให้ String ทั่ว process จะเห็น method นั้นหมด"
  puts
  puts "   class String"
  puts "     def shout = upcase + '!!!'"
  puts "   end"
  puts "   # หลังจากนี้ String ทุกตัวในทุกที่จะมี .shout"
  puts
  puts "  ──── Ruby Box แก้ปัญหานี้อย่างไร ────"
  puts "   box = Ruby::Box.new"
  puts "   box.eval(<<~RUBY)"
  puts "     class String"
  puts "       def shout = upcase + '!!!'"
  puts "     end"
  puts "     RESULT = 'hello'.shout  # ใช้ได้ใน box"
  puts "   RUBY"
  puts
  puts "   'hello'.respond_to?(:shout)  # => false (main ไม่เห็น) ✅"
  puts
  exit 0
end

# ─────────────────────────────────────────────────────────────
# แสดงปัญหาของ global monkey patch
# ─────────────────────────────────────────────────────────────
puts "── ขั้นตอนที่ 1: Monkey Patch แบบ global (ปัญหาเดิม) ──"
puts
puts "   ถ้า open String class ใน main scope:"
puts "   class String; def shout = upcase + '!!!'; end"
puts "   → method shout จะเห็นได้ทั่วทั้ง process"
puts "   → library อื่นที่ใช้ String ก็จะเห็น method shout ด้วย"
puts "   → อาจทำให้เกิด conflict ที่ debug ยาก"
puts

# ─────────────────────────────────────────────────────────────
# สร้าง Ruby::Box และ monkey patch ภายใน box
# ─────────────────────────────────────────────────────────────
puts "── ขั้นตอนที่ 2: สร้าง Ruby::Box และ patch String ภายใน box ──"
puts

begin
  box = Ruby::Box.new

  # monkey patch String ใน box เพิ่ม method shout
  # เก็บ result ไว้ใน constant เพื่อดึงออกมาทีหลัง
  box.eval(<<~RUBY)
    class String
      def shout
        upcase + "!!!"
      end

      def whisper
        downcase + "..."
      end
    end

    # ทดสอบว่าใช้ได้ใน box
    RESULT     = "hello".shout
    RESULT2    = "WORLD".whisper
    HAS_SHOUT  = "hello".respond_to?(:shout)
  RUBY

  puts "   สร้าง box สำเร็จ ✅"
  puts "   patch String#shout และ String#whisper ใน box แล้ว"
  puts

  # ─────────────────────────────────────────────────────────────
  # แสดงว่าใน box ใช้ method ได้
  # ─────────────────────────────────────────────────────────────
  puts "── ขั้นตอนที่ 3: ใน box ใช้ method ที่ patch ได้ ──"
  puts
  puts "   box::RESULT           = #{box::RESULT.inspect}   # 'hello'.shout ใน box"
  puts "   box::RESULT2          = #{box::RESULT2.inspect}  # 'WORLD'.whisper ใน box"
  puts "   box::HAS_SHOUT        = #{box::HAS_SHOUT.inspect}              # respond_to? ใน box"
  puts

  # ─────────────────────────────────────────────────────────────
  # ยืนยันว่า main scope ไม่เห็น method ที่ patch ใน box
  # ─────────────────────────────────────────────────────────────
  puts "── ขั้นตอนที่ 4: main scope ไม่เห็น method จาก box ──"
  puts

  main_has_shout   = "hello".respond_to?(:shout)
  main_has_whisper = "hello".respond_to?(:whisper)

  puts "   'hello'.respond_to?(:shout)   = #{main_has_shout}   # main ไม่เห็น shout ✅"
  puts "   'hello'.respond_to?(:whisper) = #{main_has_whisper}  # main ไม่เห็น whisper ✅"
  puts

  if !main_has_shout && !main_has_whisper
    puts "   ✅ Monkey patch ถูกแยกอยู่ใน box — ไม่รั่วออกมา main scope"
  else
    puts "   ⚠️  Method รั่วออกมา main scope (อาจเป็น bug ใน Ruby Box version นี้)"
  end
  puts

  # ─────────────────────────────────────────────────────────────
  # ลองเรียก method ที่ main scope — ควร raise NoMethodError
  # ─────────────────────────────────────────────────────────────
  puts "── ขั้นตอนที่ 5: ลองเรียก 'hello'.shout จาก main scope ──"
  puts

  begin
    result = "hello".shout
    puts "   'hello'.shout = #{result.inspect}"
    puts "   ⚠️  Method รั่วออกมา (ไม่ควรเกิด)"
  rescue NoMethodError => e
    puts "   NoMethodError ✅ — #{e.message}"
    puts "   → ยืนยัน: method shout ไม่มีใน main scope"
  end
  puts

  # ─────────────────────────────────────────────────────────────
  # Use Case: แต่ละ box มี patch ของตัวเอง
  # ─────────────────────────────────────────────────────────────
  puts "── ขั้นตอนที่ 6: Use Case — หลาย Box patch String ต่างกัน ──"
  puts

  box_loud = Ruby::Box.new
  box_soft = Ruby::Box.new

  box_loud.eval(<<~RUBY)
    class String
      def format_output = upcase + " !!!"
    end
    FORMATTED = "hello".format_output
  RUBY

  box_soft.eval(<<~RUBY)
    class String
      def format_output = downcase + " ..."
    end
    FORMATTED = "HELLO".format_output
  RUBY

  puts "   box_loud String#format_output: #{box_loud::FORMATTED.inspect}"
  puts "   box_soft String#format_output: #{box_soft::FORMATTED.inspect}"
  puts
  puts "   → แต่ละ box มี patch String ของตัวเอง แยกอิสระ ✅"
  puts

rescue => e
  puts "   ❌ เกิดข้อผิดพลาด: #{e.class}: #{e.message}"
  puts
  puts "   Ruby version: #{RUBY_VERSION}"
  puts "   อาจเป็นเพราะ Ruby Box API ยัง experimental และอาจเปลี่ยนแปลง"
end

puts "═══════════════════════════════════════════════════════"
puts "  สรุป:"
puts "  ✅ Ruby Box แยก monkey patch ไว้ใน box"
puts "  ✅ main scope ไม่ได้รับผลกระทบ"
puts "  ⚠️  Ruby Box ยัง experimental — ไม่แนะนำใช้ production"
puts "  ⚠️  Ruby Box ไม่ใช่ security sandbox"
puts "═══════════════════════════════════════════════════════"
