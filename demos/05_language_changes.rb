# ============================================================
# Demo 05 — Ruby 4: Language Changes
#
# วิธีรัน:
#   ruby demos/05_language_changes.rb
#
# หัวข้อที่ demo:
#   1. Logical operator line continuation (&& / || ขึ้นบรรทัดใหม่ได้)
#   2. *nil behavior change (ไม่เรียก nil.to_a แล้ว)
#   3. Kernel#open("|...") ถูกลบ (security)
#   4. Thread/Fiber#raise(cause:) keyword argument
#   5. Backtrace ที่สะอาดขึ้น
# ============================================================

puts "═══════════════════════════════════════════════════════"
puts "  Demo 05 — Ruby 4: Language Changes"
puts "  Ruby version: #{RUBY_VERSION}"
puts "═══════════════════════════════════════════════════════"
puts

# ─────────────────────────────────────────────────────────────
# 1. Logical Operator Line Continuation
#    Ruby 4 อนุญาตให้ && / || / and / or ขึ้นต้นบรรทัดใหม่
#    เพื่อ continue expression จากบรรทัดก่อนหน้า
# ─────────────────────────────────────────────────────────────
puts "── 1. Logical Operator Line Continuation ──"
puts
puts "  ใน Ruby 3.x บางครั้ง && / || ขึ้นบรรทัดใหม่ทำให้ parse error"
puts "  Ruby 4 แก้ให้เป็น valid syntax เพื่ออ่านง่ายขึ้น"
puts

user_logged_in = true
user_has_permission = true
feature_enabled     = true

# ตัวอย่าง: condition ยาวๆ แบ่งหลายบรรทัดอ่านง่าย
can_access =
  user_logged_in \
  && user_has_permission \
  && feature_enabled

puts "  user_logged_in     = #{user_logged_in}"
puts "  user_has_permission = #{user_has_permission}"
puts "  feature_enabled    = #{feature_enabled}"
puts
puts "  can_access ="
puts "    user_logged_in"
puts "    && user_has_permission"
puts "    && feature_enabled"
puts
puts "  can_access = #{can_access.inspect}"
puts

# อีกตัวอย่าง: || สำหรับ fallback
default_name  = nil
override_name = nil
fallback_name = "ผู้เยี่ยมชม"

display_name =
  default_name  \
  || override_name \
  || fallback_name

puts "  display_name = default_name || override_name || fallback_name"
puts "  display_name = #{display_name.inspect}"
puts
puts "  → ช่วยจัดเรียง condition ยาวๆ ให้อ่านง่ายขึ้นมาก"
puts

# ─────────────────────────────────────────────────────────────
# 2. *nil behavior change
#    Ruby 3.x: *nil → [] (เรียก nil.to_a → [])
#    Ruby 4.0: *nil → [] แบบ built-in ไม่เรียก nil.to_a อีกต่อไป
#
#    ผลลัพธ์จริงเหมือนกัน แต่ความหมายต่าง:
#    ถ้า code เก่า monkey patch NilClass#to_a → อาจกระทบ behavior
# ─────────────────────────────────────────────────────────────
puts "── 2. *nil Behavior Change ──"
puts

def collect(*args)
  args
end

result_with_nil = collect(*nil)
puts "  collect(*nil) = #{result_with_nil.inspect}"
puts
puts "  Ruby 3.x: *nil เรียก nil.to_a ก่อน → [] → splat"
puts "  Ruby 4.0: *nil = [] โดยตรง ไม่เรียก nil.to_a"
puts
puts "  ผลลัพธ์ปกติเหมือนกัน: #{result_with_nil.inspect}"
puts "  แต่ถ้า code เก่า monkey patch NilClass#to_a อาจพบ behavior ต่าง"
puts

# แสดงให้เห็นว่ามีผลกับ monkey patch
puts "  ตัวอย่าง: ถ้า monkey patch NilClass#to_a (Ruby 3.x behavior)"
puts

class NilClass
  def to_a_old_style
    [:monkey_patched_nil]
  end
end

patched_result = nil.to_a_old_style
puts "  nil.to_a_old_style = #{patched_result.inspect}   # เดิมถ้า patch to_a แบบนี้"
puts "  *nil ใน Ruby 4 จะไม่เรียก to_a → จึงไม่ได้รับผลกระทบ"
puts

result2 = collect(*nil)
puts "  collect(*nil) = #{result2.inspect}   # ยังคงเป็น []"
puts

# ─────────────────────────────────────────────────────────────
# 3. Kernel#open("|...") ถูกลบ (Security improvement)
#    Ruby 4 ลบ feature อันตรายที่อนุญาตให้รัน shell command
# ─────────────────────────────────────────────────────────────
puts "── 3. Kernel#open('|...') ถูกลบ (Security) ──"
puts
puts "  เดิม: open('|ls') รัน shell command ได้ผ่าน Ruby open()"
puts "  ปัญหา: ถ้า path มาจาก user input → command injection"
puts
puts "  Ruby 4 ลบ feature นี้ทิ้ง"
puts "  ใช้ IO.popen หรือ Open3.popen3 แทน"
puts

begin
  # ทดสอบว่า Ruby version นี้ยังมีหรือไม่
  # (ไม่รัน command จริง แค่ดูว่า raise error ไหม)
  if RUBY_VERSION >= "4.0.0"
    puts "  Ruby 4+: open('|cmd') จะ raise ArgumentError หรือถูกลบแล้ว"
    puts "  → ใช้ IO.popen แทน: IO.popen('ls', 'r') { |f| f.read }"
  else
    puts "  Ruby #{RUBY_VERSION}: open('|cmd') ยังมีอยู่"
    puts "  → Ruby 4 จะลบ feature นี้ ควรเปลี่ยนไปใช้ IO.popen"
  end
rescue => e
  puts "  #{e.class}: #{e.message}"
end

puts

# ─────────────────────────────────────────────────────────────
# 4. Thread/Fiber#raise(cause:) keyword argument
#    Ruby 4 เพิ่ม cause: keyword เหมือน raise ปกติ
# ─────────────────────────────────────────────────────────────
puts "── 4. raise(cause:) keyword argument ──"
puts
puts "  สามารถส่ง cause: ให้ exception เพื่อ chain error"
puts

begin
  original = StandardError.new("database connection failed")
  begin
    raise RuntimeError, "cannot process request", cause: original
  rescue RuntimeError => e
    puts "  error:   #{e.message}"
    puts "  cause:   #{e.cause&.message || 'nil'}"
    puts
    puts "  → ช่วย trace error chain ได้ดีขึ้น เหมาะกับ error wrapping"
  end
end

puts

# ─────────────────────────────────────────────────────────────
# 5. ErrorHighlight — แสดงตำแหน่ง error ชัดขึ้น
# ─────────────────────────────────────────────────────────────
puts "── 5. ErrorHighlight: แสดง caller + callee ──"
puts

def add(x, y) = x + y

begin
  add(1)
rescue ArgumentError => e
  puts "  Error: #{e.class}: #{e.message.lines.first.chomp}"
  puts
  puts "  Ruby 4 แสดง highlight ทั้ง caller และ callee ใน backtrace"
  puts "  ช่วยให้ debug ได้เร็วขึ้น ไม่ต้องเดาว่า argument ตัวไหนผิด"
end

puts

puts "═══════════════════════════════════════════════════════"
puts "  สรุป Language Changes ที่น่าสนใจใน Ruby 4:"
puts "  1. && / || ขึ้นต้นบรรทัดใหม่ได้ — อ่านง่ายขึ้น"
puts "  2. *nil ไม่เรียก nil.to_a — ระวัง monkey patch เก่า"
puts "  3. open('|cmd') ถูกลบ — ใช้ IO.popen แทน"
puts "  4. raise(cause:) — error chain ชัดขึ้น"
puts "  5. ErrorHighlight แสดง caller + callee — debug ง่ายขึ้น"
puts "═══════════════════════════════════════════════════════"
