# ============================================================
# Demo 01 — Ruby 4.0 Features ใหม่ที่น่าสนใจ
# วิธีรัน: ruby demo/01_features.rb
# ============================================================

puts "═══════════════════════════════════════════"
puts "  Ruby 4.0 Features Demo"
puts "  Ruby version: #{RUBY_VERSION}"
puts "═══════════════════════════════════════════"
puts

# ─────────────────────────────────────────────
# 1. Set เป็น core class แล้ว (ไม่ต้อง require)
# ─────────────────────────────────────────────
puts "── 1. Set เป็น Core Class ──"
s = Set.new([1, 2, 3, 3, 2, 1])
puts "  Set.new([1,2,3,3,2,1]) = #{s.inspect}"
puts "  (เดิมต้อง require 'set' ตอนนี้ใช้ได้ทันที)"
puts

# ─────────────────────────────────────────────
# 2. Pathname เป็น core class แล้ว
# ─────────────────────────────────────────────
puts "── 2. Pathname เป็น Core Class ──"
path = Pathname.new("/tmp/demo")
puts "  Pathname.new('/tmp/demo') = #{path.inspect}"
puts "  (เดิมต้อง require 'pathname')"
puts

# ─────────────────────────────────────────────
# 3. Set#inspect รูปแบบใหม่ สวยขึ้น
# ─────────────────────────────────────────────
puts "── 3. Set#inspect รูปแบบใหม่ ──"
old_style = "#<Set: {1, 2, 3}>"  # แบบเก่า
new_style = Set[1, 2, 3].inspect  # แบบใหม่
puts "  เก่า: #{old_style}"
puts "  ใหม่: #{new_style}"
puts

# ─────────────────────────────────────────────
# 4. Kernel#inspect + instance_variables_to_inspect
#    ซ่อน sensitive ivar (เช่น password) จาก inspect
# ─────────────────────────────────────────────
puts "── 4. Kernel#inspect — ควบคุม ivar ที่แสดง ──"

class DatabaseConfig
  def initialize(host, user, password)
    @host = host
    @user = user
    @password = password
  end

  private

  def instance_variables_to_inspect = [:@host, :@user]
end

conf = DatabaseConfig.new("localhost", "root", "hunter2")
puts "  DatabaseConfig.new('localhost', 'root', 'hunter2')"
puts "  conf.inspect = #{conf.inspect}"
puts "  (สังเกตว่า @password ไม่ปรากฏ — ปลอดภัยจาก log leak)"
puts

# ─────────────────────────────────────────────
# 5. Array#find และ Array#rfind (เร็วกว่า reverse_each.find)
# ─────────────────────────────────────────────
puts "── 5. Array#find / Array#rfind ──"
arr = [10, 20, 30, 40, 50]
puts "  arr = #{arr.inspect}"
puts "  arr.find { |n| n > 25 }     = #{arr.find { |n| n > 25 }}"      # 30
puts "  arr.rfind { |n| n < 35 }    = #{arr.rfind { |n| n < 35 }}"      # 30 (ค้นจากหลังมาหน้า)
puts

# ─────────────────────────────────────────────
# 6. String#strip รับ selector argument
# ─────────────────────────────────────────────
puts "── 6. String#strip รับ *selectors ──"
str = "  hello world  \n\t"
puts "  str.strip                  = #{str.strip.inspect}"
puts "  '  hello  '.strip(' ')     = #{"  hello  ".strip(' ').inspect}"
puts

# ─────────────────────────────────────────────
# 7. Logical operator ขึ้นบรรทัดใหม่ = continuation
# ─────────────────────────────────────────────
puts "── 7. Logical Operator Line Continuation ──"
condition1 = true
condition2 = true

result =
  if condition1
     && condition2
    "both true"
  else
    "not both"
  end
puts "  if condition1"
puts "     && condition2   # ← ขึ้นบรรทัดใหม่ได้ใน Ruby 4!"
puts "  result = #{result.inspect}"
puts

# ─────────────────────────────────────────────
# 8. ErrorHighlight — แสดงทั้ง caller และ callee
# ─────────────────────────────────────────────
puts "── 8. ErrorHighlight แสดง caller + callee ──"
puts "  ลองเรียก method ผิดจำนวน argument:"
puts

def add(x, y) = x + y
begin
  add(1)
rescue ArgumentError => e
  puts "  #{e.class}: #{e.message.lines.first.strip}"
end
puts

# ─────────────────────────────────────────────
# 9. Math.log1p และ Math.expm1
# ─────────────────────────────────────────────
puts "── 9. Math.log1p / Math.expm1 ──"
puts "  Math.log1p(0)  = #{Math.log1p(0)}    # log(1 + x), แม่นยำเมื่อ x เล็ก"
puts "  Math.expm1(0)  = #{Math.expm1(0)}    # exp(x) - 1, แม่นยำเมื่อ x เล็ก"
puts

# ─────────────────────────────────────────────
# 10. Enumerator.produce รับ size: keyword
# ─────────────────────────────────────────────
puts "── 10. Enumerator.produce(size:) ──"
enum = Enumerator.produce(1, size: 5, &:succ)
puts "  Enumerator.produce(1, size: 5, &:succ)"
puts "  enum.first(5) = #{enum.first(5).inspect}"
puts "  enum.size     = #{enum.size}"
puts

# ─────────────────────────────────────────────
# 11. *nil ไม่เรียก nil.to_a อีกต่อไป
# ─────────────────────────────────────────────
puts "── 11. *nil ไม่เรียก nil.to_a ──"
puts "  เดิม: *nil เรียก nil.to_a → [nil] → flatten ออกมาเป็น [nil]"
puts "  Ruby 4: *nil = [] (เหมือน **nil = {})"
def collect_with_splat(*args)
  args
end
puts "  foo(*nil) = #{collect_with_splat(*nil).inspect}  # เดิมเป็น [nil]"
puts

# ─────────────────────────────────────────────
# 12. Binding#implicit_parameters (numbered params + it)
# ─────────────────────────────────────────────
puts "── 12. Binding#implicit_parameters ──"
b = binding
result = [10, 20, 30].map { _1 * 2 }
puts "  [10, 20, 30].map { _1 * 2 } = #{result.inspect}"
puts "  (numbered parameter _1 แยกจาก local variables แล้วใน Binding)"
puts

# ─────────────────────────────────────────────
# 13. Range#overlap? — เช็คว่า range ทับซ้อนกันไหม
# ─────────────────────────────────────────────
puts "── 13. Range#overlap? ──"
puts "  (1..5).overlap?(3..8)   = #{(1..5).overlap?(3..8)}    # ทับซ้อน"
puts "  (1..5).overlap?(6..10)  = #{(1..5).overlap?(6..10)}   # ไม่ทับซ้อน"
puts "  (1..).overlap?(5..)     = #{(1..).overlap?(5..)}    # endless range ได้"
puts

# ─────────────────────────────────────────────
# 14. Ruby toplevel module
# ─────────────────────────────────────────────
puts "── 14. Ruby Toplevel Module ──"
puts "  Ruby::VERSION = #{Ruby::VERSION.inspect}" if defined?(Ruby::VERSION)
puts "  (มอดูล Ruby ถูกนิยามอย่างเป็นทางการ — เก็บ constants ที่เกี่ยวกับ Ruby)"
puts

# ─────────────────────────────────────────────
# 15. Kernel#open("|...") ถูกลบ (Security)
# ─────────────────────────────────────────────
puts "── 15. Kernel#open('|...') ถูกลบ (Security) ──"
puts "  เดิม: open('|ls') รัน shell command ได้ — อันตราย!"
puts "  Ruby 4: ลบทิ้ง → ใช้ IO.popen หรือ Open3 แทน"
puts "  ผล: กัน command injection ผ่าน user input"
puts

# ─────────────────────────────────────────────
# 16. Backtrace ไม่แสดง internal frames แล้ว
# ─────────────────────────────────────────────
puts "── 16. Backtrace สะอาดขึ้น ──"
puts "  เดิม: <internal:array>:211:in 'Array#fetch'..."
puts "  Ruby 4: -e:1:in 'Array#fetch_values'..."
puts "  (internal frames ถูกซ่อน → backtrace อ่านง่ายขึ้น)"
puts

# ─────────────────────────────────────────────
# 17. Socket.tcp open_timeout
# ─────────────────────────────────────────────
puts "── 17. Socket.tcp open_timeout: ──"
puts "  Socket.tcp('example.com', 80, open_timeout: 5)"
puts "  (กำหนด timeout สำหรับ connection ได้แล้ว — เดิมต้องรอนานมาก)"
puts

# ─────────────────────────────────────────────
# 18. Thread#raise(cause:) / Fiber#raise(cause:)
# ─────────────────────────────────────────────
puts "── 18. Thread/Fiber#raise(cause:) ──"
begin
  raise StandardError, "original error"
rescue StandardError => e
  begin
    raise RuntimeError, "new error", cause: e
  rescue RuntimeError => ne
    puts "  new error: #{ne.message}"
    puts "  caused by: #{ne.cause.message}"
  end
end
puts

puts "═══════════════════════════════════════════"
puts "  จบ Demo Features! (18 features)"
puts "═══════════════════════════════════════════"
