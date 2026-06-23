# ============================================================
# Demo 06 — Ruby 4: Core Class Updates
#
# วิธีรัน:
#   ruby demos/06_core_updates.rb
#
# หัวข้อที่ demo:
#   1. Array#rfind — ค้นหาจากขวาไปซ้าย
#   2. Set เป็น core class (ไม่ต้อง require "set")
#   3. Pathname เป็น core class (ไม่ต้อง require "pathname")
#   4. Math.log1p / Math.expm1 — ความแม่นยำสูงสำหรับค่าเล็ก
#   5. Enumerator.produce(size:)
#   6. Range#overlap?
#   7. Kernel#inspect + instance_variables_to_inspect
# ============================================================

puts "═══════════════════════════════════════════════════════"
puts "  Demo 06 — Ruby 4: Core Class Updates"
puts "  Ruby version: #{RUBY_VERSION}"
puts "═══════════════════════════════════════════════════════"
puts

# ─────────────────────────────────────────────────────────────
# 1. Array#rfind — หา element จากขวาไปซ้าย
#    เหมาะกับ: หา match ล่าสุด, log entry สุดท้าย, latest event
# ─────────────────────────────────────────────────────────────
puts "── 1. Array#rfind — ค้นหาจากขวาไปซ้าย ──"
puts
puts "  เหมาะกับ: หา match ล่าสุดใน array เช่น log entry สุดท้าย"
puts

events = [
  { type: :login,   user: "Alice", time: "09:00" },
  { type: :logout,  user: "Bob",   time: "09:30" },
  { type: :login,   user: "Charlie", time: "10:00" },
  { type: :error,   user: "Alice", time: "10:15" },
  { type: :login,   user: "Dave",  time: "10:30" },
]

# Array#rfind: ค้นหาจากขวาไปซ้าย (ล่าสุดก่อน)
if events.respond_to?(:rfind)
  last_login = events.rfind { |e| e[:type] == :login }
  puts "  events.rfind { |e| e[:type] == :login }"
  puts "  last login = #{last_login.inspect}"
  puts
  puts "  → ได้ event ล่าสุด (Dave 10:30) ไม่ใช่ event แรก (Alice 09:00)"
else
  # Fallback สำหรับ Ruby < 4.0
  last_login = events.reverse.find { |e| e[:type] == :login }
  puts "  Ruby #{RUBY_VERSION} ไม่มี Array#rfind"
  puts "  → Fallback: events.reverse.find { |e| e[:type] == :login }"
  puts "  last login = #{last_login.inspect}"
  puts
  puts "  Ruby 4 เพิ่ม rfind เพื่อให้ทำได้โดยตรงโดยไม่ต้องสร้าง array ใหม่"
end

puts
arr = [1, 3, 5, 2, 4, 6, 3, 7]
puts "  arr = #{arr.inspect}"

if arr.respond_to?(:rfind)
  puts "  arr.find  { |n| n > 3 } = #{arr.find  { |n| n > 3 }.inspect}   # เจอ 5 (ซ้ายสุด)"
  puts "  arr.rfind { |n| n > 3 } = #{arr.rfind { |n| n > 3 }.inspect}   # เจอ 7 (ขวาสุด)"
else
  puts "  arr.find        { |n| n > 3 } = #{arr.find { |n| n > 3 }.inspect}   # เจอ 5 (ซ้ายสุด)"
  puts "  arr.reverse.find{ |n| n > 3 } = #{arr.reverse.find { |n| n > 3 }.inspect}   # เจอ 7 (ขวาสุด) [fallback]"
end

puts

# ─────────────────────────────────────────────────────────────
# 2. Set เป็น core class
#    Ruby < 4.0: ต้อง require "set"
#    Ruby 4.0+:  ใช้ได้ทันที ไม่ต้อง require
# ─────────────────────────────────────────────────────────────
puts "── 2. Set เป็น Core Class ──"
puts
puts "  เดิม: require 'set'  ก่อนใช้"
puts "  Ruby 4: ใช้ Set ได้เลย ไม่ต้อง require"
puts

# รองรับทั้ง Ruby 3.x และ 4.x
begin
  require "set" unless defined?(Set)
rescue LoadError
  # Set เป็น core แล้วใน Ruby 4
end

tags = Set["ruby", "rails", "ruby", "yjit", "rails"]
puts "  Set[\"ruby\", \"rails\", \"ruby\", \"yjit\", \"rails\"]"
puts "  = #{tags.inspect}"
puts "  size = #{tags.size}   # ลบ duplicate อัตโนมัติ"
puts

puts "  ตัวอย่างใช้งาน:"
visited_pages = Set.new
visited_pages << "/home"
visited_pages << "/about"
visited_pages << "/home"   # เพิ่มซ้ำ — จะถูกละเว้น
visited_pages << "/contact"
puts "  visited_pages = #{visited_pages.to_a.sort.inspect}"
puts "  (ไม่มี /home ซ้ำ)"
puts

# ─────────────────────────────────────────────────────────────
# 3. Pathname เป็น core class
# ─────────────────────────────────────────────────────────────
puts "── 3. Pathname เป็น Core Class ──"
puts
puts "  เดิม: require 'pathname'  ก่อนใช้"
puts "  Ruby 4: ใช้ Pathname ได้เลย"
puts

begin
  require "pathname" unless defined?(Pathname)
rescue LoadError
  # Pathname เป็น core แล้วใน Ruby 4
end

path = Pathname.new("/home/user/projects/demo")
puts "  path = Pathname.new('/home/user/projects/demo')"
puts "  path.basename   = #{path.basename.inspect}"
puts "  path.dirname    = #{path.dirname.inspect}"
puts "  path.extname    = #{path.extname.inspect}"
puts "  path.join('app') = #{path.join('app').inspect}"
puts

# ─────────────────────────────────────────────────────────────
# 4. Math.log1p / Math.expm1
#    ฟังก์ชัน math ที่แม่นยำสำหรับค่าขนาดเล็ก (x ≈ 0)
# ─────────────────────────────────────────────────────────────
puts "── 4. Math.log1p และ Math.expm1 ──"
puts
puts "  เหมาะกับงาน numeric ที่ต้องการความแม่นยำกับค่าขนาดเล็ก"
puts "  เช่น ดอกเบี้ย, probability, signal processing"
puts

x = 0.001

# Math.log1p(x) แม่นยำกว่า Math.log(1 + x) เมื่อ x เล็ก
puts "  x = #{x}"
puts
puts "  Math.log(1 + x)   = #{Math.log(1 + x)}"
puts "  Math.log1p(x)     = #{Math.log1p(x)}   # แม่นยำกว่าเมื่อ x เล็ก"
puts
puts "  Math.exp(x) - 1   = #{Math.exp(x) - 1}"
puts "  Math.expm1(x)     = #{Math.expm1(x)}   # แม่นยำกว่าเมื่อ x เล็ก"
puts
puts "  ทำไมต่าง? floating point เมื่อ x เล็กมาก 1 + x ≈ 1 → สูญเสีย precision"
puts "  log1p และ expm1 คำนวณโดยตรงโดยไม่เพิ่ม 1 ก่อน"
puts

# ─────────────────────────────────────────────────────────────
# 5. Enumerator.produce(size:)
#    สร้าง lazy enumerator ที่รู้จำนวนล่วงหน้า
# ─────────────────────────────────────────────────────────────
puts "── 5. Enumerator.produce(size:) ──"
puts

begin
  enum = Enumerator.produce(1, size: 5, &:succ)
  puts "  Enumerator.produce(1, size: 5, &:succ)"
  puts "  enum.first(5) = #{enum.first(5).inspect}"
  puts "  enum.size     = #{enum.size}"
  puts "  → รู้ขนาดล่วงหน้า ช่วยให้ lazy enum ทำงานร่วมกับ method ที่ต้องการ size ได้"
rescue ArgumentError => e
  puts "  (Enumerator.produce(size:) อาจไม่รองรับ Ruby #{RUBY_VERSION}: #{e.message})"
  puts "  ตัวอย่าง: Enumerator.produce(1, size: 5, &:succ).first(5)"
end

puts

# ─────────────────────────────────────────────────────────────
# 6. Range#overlap?
#    เช็คว่า 2 range ทับซ้อนกันไหม
# ─────────────────────────────────────────────────────────────
puts "── 6. Range#overlap? ──"
puts
puts "  เช็คว่า range สองตัวทับซ้อนกันหรือไม่"
puts

if (1..5).respond_to?(:overlap?)
  puts "  (1..5).overlap?(3..8)  = #{(1..5).overlap?(3..8)}    # ทับซ้อนกัน"
  puts "  (1..5).overlap?(6..10) = #{(1..5).overlap?(6..10)}   # ไม่ทับซ้อน"
  puts "  (1..5).overlap?(5..8)  = #{(1..5).overlap?(5..8)}    # แตะกันที่ 5"
  puts "  (1..).overlap?(5..)    = #{(1..).overlap?(5..)}    # endless range ก็ได้"
else
  puts "  (Range#overlap? ยังไม่มีใน Ruby #{RUBY_VERSION})"
  puts "  Ruby 4 เพิ่ม Range#overlap? เพื่อใช้แทน"
  puts "  range_a.begin <= range_b.end && range_b.begin <= range_a.end"
end

puts

# ─────────────────────────────────────────────────────────────
# 7. Kernel#inspect + instance_variables_to_inspect
#    ซ่อน sensitive ivar จาก inspect output
# ─────────────────────────────────────────────────────────────
puts "── 7. instance_variables_to_inspect — ซ่อน sensitive field ──"
puts

class UserCredential
  def initialize(username, password, api_key)
    @username = username
    @password = password
    @api_key  = api_key
  end

  private

  # กำหนดว่าให้แสดงเฉพาะ field ที่ปลอดภัย
  def instance_variables_to_inspect
    [:@username]
  end
end

cred = UserCredential.new("alice", "super_secret_123", "sk-abc123xyz")
puts "  UserCredential.new('alice', 'super_secret_123', 'sk-abc123xyz')"
puts "  cred.inspect = #{cred.inspect}"
puts
puts "  → @password และ @api_key ไม่ปรากฏใน inspect"
puts "  → ป้องกัน sensitive data รั่วผ่าน log หรือ error message"
puts

puts "═══════════════════════════════════════════════════════"
puts "  สรุป Core Updates ที่น่าสนใจ:"
puts "  1. Array#rfind — หา element ล่าสุดได้โดยตรง"
puts "  2. Set เป็น core — ไม่ต้อง require 'set'"
puts "  3. Pathname เป็น core — ไม่ต้อง require 'pathname'"
puts "  4. Math.log1p/expm1 — ความแม่นยำสูงสำหรับค่าเล็ก"
puts "  5. Range#overlap? — เช็คทับซ้อน range"
puts "  6. inspect ซ่อน sensitive field ได้"
puts "═══════════════════════════════════════════════════════"
