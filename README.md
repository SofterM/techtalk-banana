# Ruby 4 Tech Talk Demo

**Owner:** Intern  
**Date:** Friday, June 26, 2026  
**Topic:** Ruby 4 — Isolation, Performance, and Runtime Improvements

---

## Project นี้คืออะไร

Demo project สำหรับประกอบ Tech Talk เรื่อง **Ruby 4** โดยเน้น 3 เรื่องหลัก:

1. **Isolation** — Ruby Box แยก definition ภายใน process เดียว
2. **Performance** — YJIT (mature) และ ZJIT (experimental) JIT compiler
3. **Runtime / Core improvements** — Language changes, core class updates, Ractor improvements

Project นี้เป็น Ruby script ล้วนๆ ไม่ต้องใช้ Rails ตั้ง setup ง่าย รันได้ทันที

---

## Requirements

| สิ่งที่ต้องการ | Version | หมายเหตุ |
|---|---|---|
| Ruby | 4.0.0 (แนะนำ) | Ruby Box และ ZJIT ต้องการ Ruby 4.0+ |
| Ruby | 3.2+ (อย่างน้อย) | บาง demo รันได้บน Ruby 3.x พร้อม fallback |
| Bundler | ตาม Ruby | สำหรับ install gem |
| Shell | bash / zsh | สำหรับรัน scripts (macOS/Linux/WSL) |

> **Windows:** ใช้ Git Bash หรือ WSL เพื่อรัน shell script

---

## Install

```bash
# Clone หรือ copy โปรเจกต์นี้ลงเครื่อง
cd ruby4-tech-talk-demo

# ติดตั้ง dependencies
bundle install
```

### ติดตั้ง Ruby 4.0.0

```bash
# ใช้ rbenv
rbenv install 4.0.0
rbenv local 4.0.0

# ใช้ asdf
asdf install ruby 4.0.0
asdf local ruby 4.0.0

# ใช้ Docker
docker run --rm -it rubylang/ruby:4.0.0 bash
```

---

## Ruby 4 Overview

Ruby 4 เป็น **major release** ที่ไม่ได้เพิ่มแค่ syntax ใหม่ แต่เป็นการวาง **foundation ของ runtime รุ่นใหม่** โดยเน้น 3 เรื่องหลัก:

```
┌─────────────────────────────────────────────────────────┐
│                     Ruby 4.0                            │
├───────────────┬─────────────────┬───────────────────────┤
│  Isolation    │   Performance   │   Runtime / Core      │
│  Ruby Box     │   YJIT (mature) │   Language changes    │
│               │   ZJIT (new)    │   Core class updates  │
│               │                 │   Ractor improvements │
└───────────────┴─────────────────┴───────────────────────┘
```

---

## Ruby 4 Features ที่น่าสนใจ

| Feature | สรุป | สถานะ |
|---|---|---|
| **Ruby Box** | แยก definition / monkey patch ภายใน process | Experimental |
| **ZJIT** | JIT compiler ใหม่แบบ method-based | Experimental |
| **YJIT** | JIT compiler เดิม — ยังสำคัญและ mature | Production-ready |
| **Ractor improvements** | Ractor::Port, #join, #value API ใหม่ | ปรับปรุงแล้ว |
| **Language changes** | && / \|\| ขึ้นบรรทัดใหม่, *nil behavior, ลบ open("\|cmd") | Stable |
| **Core class updates** | Array#rfind, Set เป็น core, Pathname เป็น core | Stable |
| **Math functions** | Math.log1p, Math.expm1 | Stable |
| **Inspect control** | instance_variables_to_inspect ซ่อน sensitive field | Stable |

---

## Ruby Box คืออะไร / ใช้ทำอะไร

**Ruby Box** คือพื้นที่แยก definition ภายใน **Ruby process เดียว**  
เหมือน "ห้องแยก" ที่มี class, module, constant และ monkey patch ของตัวเอง

```
┌─── Ruby Process ────────────────────────────────────┐
│                                                     │
│  Main scope           Ruby::Box                     │
│  ┌───────────────┐    ┌──────────────────────────┐  │
│  │ APP_NAME =    │    │ APP_NAME = "Inside Box"  │  │
│  │ "Main App"    │    │ class Greeter ...         │  │
│  │               │    │ String#shout  ←─┐         │  │
│  │ String ──────────────────────────────┘ (ไม่รั่ว)│  │
│  └───────────────┘    └──────────────────────────┘  │
│                                                     │
└─────────────────────────────────────────────────────┘
```

### ใช้ทำอะไร

- **แยก monkey patch** ไม่ให้กระทบ main app
- **ทดลอง library หรือ dependency** โดยไม่กระทบ environment หลัก
- **Test isolation** — รัน test ที่มี patch แยกกัน
- **ทดลอง upgrade code** โดยไม่กระทบพื้นที่หลัก
- **Foundation** สำหรับแนวคิดแยก application/library ใน process เดียว

### วิธีใช้งาน

```ruby
# ต้องเปิดด้วย environment variable ก่อนรัน
# RUBY_BOX=1 ruby your_script.rb

box = Ruby::Box.new

box.eval(<<~RUBY)
  class String
    def shout = upcase + "!!!"
  end
  RESULT = "hello".shout
RUBY

puts box::RESULT           # => "HELLO!!!"
puts "hello".respond_to?(:shout)  # => false (main ไม่เห็น)
```

### ข้อควรระวัง

- ยัง **experimental** ใน Ruby 4.0
- เปิดด้วย `RUBY_BOX=1` ก่อนรัน process
- **ไม่ใช่ Docker** — ไม่ได้แยก process หรือ filesystem
- **ไม่ใช่ security sandbox** — code ใน box ยังเข้าถึง IO/network ได้
- native extension บางตัวอาจมีปัญหาร่วมกับ Ruby Box
- อาจมี performance overhead

---

## YJIT คืออะไร / ใช้ทำอะไร

**YJIT** (Yet Another JIT) คือ JIT compiler ใน CRuby สร้างโดยทีม Shopify  
ทำหน้าที่ **compile Ruby code path ที่ถูกรันบ่อยๆ** ให้เป็น machine code

```
Ruby source  →  Bytecode  →  [YJIT compiles hot paths]  →  Machine code
                              ↑ hot method ถูกรัน N ครั้ง
```

### ใช้ทำอะไร

- **เพิ่ม performance** ให้ Ruby application โดยไม่ต้องแก้ code
- เหมาะกับ **workload ที่มี hot path** เช่น web app, Rails, background jobs
- ใช้งานใน production จริงที่ Shopify, GitHub แล้ว
- **เปิดด้วย** `ruby --yjit your_script.rb`

### ข้อควรระวัง

- มี **warmup** — JIT ต้องรอสังเกต hot path ก่อน compile
- ใช้ **memory เพิ่ม** สำหรับ JIT code
- ไม่ได้ทำให้ **ทุก code เร็วขึ้นเสมอ**
- ผลลัพธ์ขึ้นอยู่กับ workload, Ruby build, OS และ CPU

---

## ZJIT คืออะไร / ใช้ทำอะไร

**ZJIT** คือ JIT compiler **ใหม่** ใน Ruby 4 เขียนด้วย Rust  
เป็น **method-based JIT** ที่ใช้ profile information จาก interpreter เพื่อช่วย optimize

### ความต่างจาก YJIT

| | YJIT | ZJIT |
|---|---|---|
| Compilation unit | Basic block | Method |
| IR | Low-level | SSA IR |
| Optimizations | Basic | ระดับสูงกว่า (constant folding, inlining) |
| Maturity | Production-ready | Experimental |
| เปิดด้วย | `--yjit` | `--zjit` |

### ใช้ทำอะไร

- **ทดลองทิศทางใหม่** ของ Ruby JIT
- เป็น **next generation** ที่จะเพิ่ม performance ceiling ในอนาคต
- ZJIT ใช้ profile จาก interpreter → optimize ได้ดีกว่าในระยะยาว

### ข้อควรระวัง

- ยัง **experimental** ใน Ruby 4.0
- อาจต้องการ **Ruby build ที่รองรับ ZJIT** (และ Rust ≥ 1.85 ถ้า build เอง)
- **ยังไม่ควรสรุปว่าเร็วกว่า YJIT เสมอ**
- YJIT ยัง **mature และเหมาะกับ production มากกว่า** ในตอนนี้
- เป้าหมาย Ruby 4.1: เท่าหรือเร็วกว่า YJIT

---

## Demo List

| ไฟล์ | หัวข้อ | ต้องการ |
|---|---|---|
| `demos/01_ruby_box_constants.rb` | Ruby Box: แยก constant | `RUBY_BOX=1` + Ruby 4.0+ |
| `demos/02_ruby_box_monkey_patch.rb` | Ruby Box: แยก monkey patch | `RUBY_BOX=1` + Ruby 4.0+ |
| `demos/03_yjit_benchmark.rb` | YJIT vs Interpreter benchmark | Ruby 3.1+ |
| `demos/04_zjit_benchmark.rb` | Interpreter / YJIT / ZJIT comparison | Ruby 4.0+ สำหรับ ZJIT |
| `demos/05_language_changes.rb` | Language changes ใน Ruby 4 | Ruby 3.2+ |
| `demos/06_core_updates.rb` | Core class updates | Ruby 3.2+ |
| `demos/07_ractor_demo.rb` | Ractor parallel + Port API | Ruby 3.0+ |
| `demos/08_benchmark_methodology.rb` | Benchmark methodology | Ruby 3.1+ |

---

## วิธีรัน Ruby Box Demo

```bash
# Demo 1: Constant Isolation
RUBY_BOX=1 ruby demos/01_ruby_box_constants.rb

# Demo 2: Monkey Patch Isolation
RUBY_BOX=1 ruby demos/02_ruby_box_monkey_patch.rb
```

> **ถ้าเจอ error:** ตรวจสอบว่าใส่ `RUBY_BOX=1` แล้ว และ Ruby version เป็น 4.0+

---

## วิธีรัน YJIT Demo

```bash
# Interpreter (baseline)
ruby demos/03_yjit_benchmark.rb

# YJIT
ruby --yjit demos/03_yjit_benchmark.rb
```

เปรียบเทียบ IPS (iterations per second) จากทั้งสองแบบ

---

## วิธีรัน ZJIT Demo

```bash
# Interpreter
ruby demos/04_zjit_benchmark.rb

# YJIT
ruby --yjit demos/04_zjit_benchmark.rb

# ZJIT (ต้องการ Ruby 4.0+ build พิเศษ)
ruby --zjit demos/04_zjit_benchmark.rb
```

> **ถ้า --zjit error:** Ruby build ของคุณอาจไม่รองรับ ZJIT  
> ลองใช้ Docker: `docker run --rm -it rubylang/ruby:4.0.0 bash`

---

## วิธีรัน Language Changes Demo

```bash
ruby demos/05_language_changes.rb
```

สิ่งที่จะเห็น:
- `&&` / `||` ขึ้นต้นบรรทัดใหม่เพื่อ continue expression
- `*nil` behavior change
- `Kernel#open("|cmd")` ถูกลบ
- `raise(cause:)` keyword argument

---

## วิธีรัน Core Updates Demo

```bash
ruby demos/06_core_updates.rb
```

สิ่งที่จะเห็น:
- `Array#rfind` ค้นหาจากขวาไปซ้าย
- `Set` เป็น core class (ไม่ต้อง require)
- `Pathname` เป็น core class
- `Math.log1p` / `Math.expm1`
- `Range#overlap?`
- `instance_variables_to_inspect`

---

## วิธีรัน Ractor Demo

```bash
ruby demos/07_ractor_demo.rb
```

สิ่งที่จะเห็น:
- Ractor ทำงาน parallel จริง
- `Ractor::Port` API ใหม่ใน Ruby 4
- Shareable object constraint
- `Ractor#join` และ `Ractor#value`

---

## Benchmark Methodology

Benchmark ที่ดีต้องคำนึงถึง:

1. **Warmup** — JIT ต้องสังเกต hot path ก่อน compile ถ้าไม่มี warmup ผลเพี้ยน
2. **รันหลายรอบ** — ไม่ตัดสินจากรอบเดียว
3. **Workload ใกล้เคียงจริง** — micro benchmark อาจไม่ตรงกับ production
4. **Environment เดียวกัน** — CPU, OS, Ruby build มีผลต่อผลลัพธ์
5. **Memory usage** สำคัญพอๆ กับ speed — JIT ใช้ memory เพิ่ม

```bash
# รัน benchmark methodology demo
ruby         demos/08_benchmark_methodology.rb
ruby --yjit  demos/08_benchmark_methodology.rb
ruby --zjit  demos/08_benchmark_methodology.rb

# หรือใช้ script
bash scripts/benchmark_all.sh
```

ดูรายละเอียดเพิ่มเติม: [docs/benchmark_notes.md](docs/benchmark_notes.md)

---

## ตารางเปรียบเทียบ Ruby Box / YJIT / ZJIT / Ractor

| Topic | What it is | เปิดใช้งาน | ใช้ทำอะไร | Maturity | Caveat |
|---|---|---|---|---|---|
| **Ruby Box** | พื้นที่แยก definition ภายใน process | `RUBY_BOX=1` | test isolation, monkey patch isolation, ทดลอง dependency | Experimental | ไม่ใช่ security sandbox, native extension อาจมีปัญหา |
| **YJIT** | JIT compiler ใน CRuby | `ruby --yjit` | เพิ่ม performance ให้ hot Ruby code | Mature (production-ready) | มี warmup และใช้ memory เพิ่ม |
| **ZJIT** | method-based JIT ใหม่ใน Ruby 4 | `ruby --zjit` | ทดลองทิศทางใหม่ของ Ruby JIT | Experimental | ยังไม่ควรใช้ production, ไม่ได้เร็วกว่า YJIT เสมอ |
| **Ractor** | parallel execution model | Ruby API | งาน parallel / CPU-bound | ปรับปรุงใน Ruby 4 | ใช้งานยากกว่า thread, ต้องระวัง shareable object |

---

## ข้อควรระวังตอนนำเสนอ

- **อย่าพูดว่า** Ruby Box ปลอดภัยเหมือน Docker หรือ security sandbox
- **อย่าพูดว่า** ZJIT เร็วกว่า YJIT เสมอ — ยังไม่ใช่ ณ Ruby 4.0
- **อย่าพูดว่า** benchmark demo คือผล production จริง
- **ต้องบอกว่า** Ruby Box และ ZJIT ยัง experimental
- **ถ้า ZJIT error:** อาจเป็นเพราะ Ruby build ไม่รองรับ ZJIT (ไม่ใช่ bug ของ demo)
- **ถ้า Ruby Box error:** ตรวจสอบว่าใส่ `RUBY_BOX=1` ตั้งแต่เริ่ม process
- YJIT/ZJIT **อาจใช้ memory เพิ่ม** — ควรวัด memory ด้วย ไม่ใช่แค่ speed
- JIT **ต้องมี warmup** และผลลัพธ์ขึ้นอยู่กับ workload จริง

---

## Key Takeaways

1. Ruby 4 เป็น major release ที่เน้น **runtime foundation** ไม่ใช่แค่ syntax ใหม่
2. Ruby Box ช่วย **แยก definition / monkey patch** ภายใน process เดียว
3. Ruby Box น่าสนใจสำหรับ **test isolation และ dependency experiment** แต่ยัง experimental
4. **YJIT** คือ JIT ที่ mature กว่าและ **เหมาะกับ production มากกว่า** ในตอนนี้
5. **ZJIT** คือทิศทางใหม่ของ Ruby JIT — เป็น foundation สำหรับอนาคต แต่ยัง experimental
6. Benchmark ต้องมี **warmup** และต้องวัดกับ **workload จริง**
7. Demo benchmark ใช้เพื่อ **สอน concept** ไม่ใช่ตัดสิน production performance

---

## Command สำหรับ Tech Talk

```bash
# ติดตั้ง
bundle install

# Ruby Box Demo
RUBY_BOX=1 ruby demos/01_ruby_box_constants.rb
RUBY_BOX=1 ruby demos/02_ruby_box_monkey_patch.rb

# YJIT Demo
ruby demos/03_yjit_benchmark.rb
ruby --yjit demos/03_yjit_benchmark.rb

# JIT Comparison
ruby demos/04_zjit_benchmark.rb
ruby --yjit demos/04_zjit_benchmark.rb
ruby --zjit demos/04_zjit_benchmark.rb

# Language & Core
ruby demos/05_language_changes.rb
ruby demos/06_core_updates.rb
ruby demos/07_ractor_demo.rb
ruby demos/08_benchmark_methodology.rb

# Script รัน all-in-one
bash scripts/run_all.sh
bash scripts/compare_jit.sh
bash scripts/benchmark_all.sh
```

---

## References

| | URL |
|---|---|
| Ruby 4.0.0 Release Notes | https://www.ruby-lang.org/en/news/2025/12/25/ruby-4-0-0-released/ |
| Ruby::Box Documentation | https://docs.ruby-lang.org/en/master/Ruby/Box.html |
| YJIT Documentation | https://docs.ruby-lang.org/en/master/jit/yjit_md.html |
| ZJIT Documentation | https://docs.ruby-lang.org/en/master/jit/zjit_md.html |
| Ruby 4.0 NEWS | https://docs.ruby-lang.org/en/v4.0.0/NEWS_md.html |
| ZJIT Blog (Shopify) | https://railsatscale.com/2025-12-24-launch-zjit/ |
