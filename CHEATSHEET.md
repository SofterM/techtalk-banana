# Ruby 4 Tech Talk — Cheat Sheet (สรุปสำหรับวันพูด)

## Timeline (ประมาณ 45 นาที + Q&A)

| เวลา | บท | สิ่งที่ทำ |
|------|-----|---------|
| 0–5 min | Intro | เกริ่นนำ Ruby 4.0 ออกเมื่อไหร่ อะไรใหม่บ้าง |
| 5–15 min | Ruby Box | อธิบาย + demo isolation |
| 15–20 min | YJIT | ทบทวน YJIT (เพราะหลายคนอาจไม่รู้จัก) |
| 20–30 min | ZJIT | ทำไมต้องสร้างใหม่ + demo benchmark |
| 30–35 min | Ractor | Ractor::Port API ใหม่ + demo parallel |
| 35–40 min | Features | Language + stdlib highlights |
| 40–45 min | Q&A | ถามตอบ |

---

## Key Talking Points

### Ruby Box
- **ปัญหา:** Monkey patch ใน Ruby = global side effect ไม่มีทางจำกัด
- **แก้:** `Ruby::Box` สร้าง sandbox แยก definitions
- **เปิด:** `RUBY_BOX=1`
- **สถานะ:** Experimental — ยังไม่ใช้ production

### YJIT
- Default JIT ใน Ruby 4.0
- Compile เร็ว, overhead ต่ำ
- Production-ready (Shopify, GitHub)
- ~1.4–1.7x เร็วกว่า interpreter บน Rails

### ZJIT
- JIT ใหม่ เขียนด้วย Rust
- Method-based compilation (ใหญ่กว่า YJIT ที่เป็น basic block)
- SSA IR → ทำ optimization ระดับสูงได้ (constant folding, inlining)
- เป้าหมาย 4.1: เร็วกว่า YJIT
- สถานะ 4.0: เร็วกว่า interpreter แต่ยังไม่เท่า YJIT

### Ractor
- `Ractor::Port` แทน `yield`/`take`
- `Ractor#join`, `Ractor#value` เหมือน Thread
- ใกล้หลุด "experimental" ในรุ่นถัดไป
- Performance: lock-free hash, ลด cache contention

---

## คำถามที่อาจถูกถาม (เตรียมคำตอบ)

**Q: ควรใช้ ZJIT ใน production ไหม?**  
A: ยังไม่ควรใน 4.0 — เร็วกว่า interpreter แต่ยังไม่เท่า YJIT และอาจมี crash รอให้ 4.1

**Q: Ruby Box เหมือน gem ไหม?**  
A: ไม่เหมือน — Box แยก definitions ในระดับ VM ในขณะที่ gem เป็นระบบ package ระดับสูง Box อาจเป็น foundation ของ package system ในอนาคต

**Q: YJIT จะหายไหม?**  
A: ไม่ — YJIT ยังเป็น default และทีมยังดูแลต่อ ZJIT เป็น "รุ่นถัดไป" ที่กำลังพัฒนาควบคู่

**Q: ต้องติดตั้ง Rust ไหม?**  
A: ถ้า build Ruby เองต้องมี Rust ≥ 1.85 สำหรับ YJIT/ZJIT แต่ถ้าใช้ binary distribution (rbenv, asdf, docker) ไม่ต้อง

**Q: บน Windows ใช้ได้ไหม?**  
A: YJIT รองรับ Windows (x64) ZJIT ก็รองรับ แต่ต้อง build ด้วย Rust

---

## Commands สำหรับ Demo

```bash
# Features
ruby demo/01_features.rb

# Ruby Box (ต้องเปิด env var)
RUBY_BOX=1 ruby demo/02_ruby_box.rb

# YJIT vs Interpreter
ruby             demo/03_yjit_benchmark.rb
ruby --yjit      demo/03_yjit_benchmark.rb

# JIT 3 แบบ
ruby             demo/04_zjit_benchmark.rb
ruby --yjit      demo/04_zjit_benchmark.rb
ruby --zjit      demo/04_zjit_benchmark.rb

# Ractor
ruby demo/05_ractor_port.rb
```

---

## ติดตั้ง Ruby 4.0 สำหรับทดลอง

```bash
# ใช้ rbenv
rbenv install 4.0.0
rbenv global 4.0.0

# ใช้ asdf
asdf install ruby 4.0.0
asdf global ruby 4.0.0

# Docker
docker run --rm -it rubylang/ruby:4.0.0 ruby -v
```
