# Benchmark Methodology

Benchmark ใน project นี้มีไว้เพื่อให้เห็นวิธีวัดและเปรียบเทียบเบื้องต้น  
**ไม่ใช่ข้อสรุปสำหรับ production**

---

## สิ่งที่ benchmark ที่ดีควรระวัง

- **ต้องมี warmup** เพราะ JIT ต้องใช้เวลารู้ว่า code path ไหนรันบ่อยก่อนถึงจะ compile
- **ต้องรันหลายรอบ** ไม่ควรตัดสินจากผลรอบเดียว เพราะ noise อาจสูงมาก
- **ต้องใช้ workload ที่ใกล้เคียงงานจริง** — micro benchmark อาจไม่ตรงกับ production
- **CPU, OS, Ruby build, memory และ background process** มีผลต่อผลลัพธ์
- **benchmark สั้นเกินไป** อาจวัด noise มากกว่าวัด performance จริง
- **micro benchmark ≠ production speed** ผลที่เห็นในการทดสอบอาจไม่ตรงกับ production
- **memory usage สำคัญพอๆ กับ speed** — JIT ใช้ memory เพิ่ม อาจกดดัน GC
- **YJIT/ZJIT อาจเร็วขึ้นเฉพาะ hot path** — code ที่รันน้อยครั้งอาจไม่ได้ประโยชน์

---

## Metrics ที่ควรดู

| สิ่งที่วัด | ความหมาย | ข้อควรระวัง |
|---|---|---|
| IPS | จำนวนครั้งที่รันได้ต่อวินาที | สูงกว่าไม่ได้แปลว่า production เร็วกว่าเสมอ |
| Warmup | ช่วงให้ JIT เรียนรู้ hot path | ถ้าไม่มี warmup ผลอาจเพี้ยน |
| Memory | หน่วยความจำที่ใช้ | JIT มักใช้ memory เพิ่ม อาจกดดัน GC |
| Workload | งานที่ใช้ทดสอบ | ต้องใกล้เคียงงานจริงจึงจะมีความหมาย |
| Ruby build | วิธี build Ruby | มีผลกับ YJIT/ZJIT support และ performance |
| OS / CPU | สภาพแวดล้อมเครื่อง | เครื่องต่างกันผลต่างกันได้มาก |

---

## ประเภท Workload และผลที่คาดหวัง

### CPU-bound Workload
งานที่คำนวณซ้ำๆ เช่น loop คณิตศาสตร์, recursive function, hot method dispatch

- **เหมาะสำหรับ:** ดู hot path ที่คำนวณซ้ำ — JIT มักช่วยได้ชัดที่สุด
- **ตัวอย่าง:** Fibonacci, คำนวณคะแนน, prime number sieve

### Object-heavy Workload
งานที่สร้าง object จำนวนมาก เช่น hash, array, string, custom object

- **เหมาะสำหรับ:** ดูผลกระทบจาก allocation และ GC pressure
- **ข้อควรระวัง:** JIT อาจช่วยน้อยกว่าเพราะ bottleneck อยู่ที่ GC ไม่ใช่ CPU computation

### Mixed Workload
รวม string manipulation + computation + method dispatch

- **ใกล้เคียง real app มากขึ้น** แต่ยังไม่ใช่ production benchmark
- **ผลขึ้นกับสัดส่วน** CPU vs allocation ใน workload

---

## ประโยคที่ควรพูดตอนนำเสนอ

> "Benchmark นี้เป็น demo ให้เห็นวิธีเปิด YJIT/ZJIT และดูผลเบื้องต้นครับ  
> แต่ผลจริงใน production ต้องวัดกับ workload จริงของ application  
> เช่น request จริง, background job จริง หรือ test suite จริง  
> เพราะ JIT จะได้ผลดีมากน้อยขึ้นกับ hot path ของระบบ"

---

## วิธีอ่านผล benchmark-ips

```
calc_score(5k users)     12.345k i/s  ±  2.34%
                   fastest: 12.345k i/s
```

- **i/s** = iterations per second (รันได้กี่ครั้งต่อวินาที)
- **±%** = standard deviation (ความแปรผัน) — ยิ่งน้อยยิ่งดี
- เปรียบเทียบ i/s ระหว่าง Interpreter / YJIT / ZJIT

---

## วิธีรัน Benchmark ครบทั้ง 3 Mode

```bash
# รัน benchmark แต่ละ demo ทีละแบบ
ruby         demos/08_benchmark_methodology.rb
ruby --yjit  demos/08_benchmark_methodology.rb
ruby --zjit  demos/08_benchmark_methodology.rb

# หรือใช้ script ที่เตรียมไว้
bash scripts/benchmark_all.sh
```

---

## สิ่งที่ควร/ไม่ควรพูดตอนนำเสนอ

| ✅ พูดได้ | ❌ อย่าพูด |
|---|---|
| "YJIT ให้ IPS สูงกว่า Interpreter ใน workload นี้" | "YJIT เร็วกว่า Interpreter เสมอ" |
| "ZJIT ยัง experimental — ผลอาจต่างกับ YJIT" | "ZJIT เร็วกว่า YJIT แล้ว" |
| "ผลขึ้นอยู่กับ workload จริงของ application" | "benchmark นี้คือผล production จริง" |
| "YJIT เหมาะกับ production มากกว่าในตอนนี้" | "ใช้ ZJIT ใน production เลยได้" |

---

## Key Takeaways

1. **Benchmark ต้องวัดหลายรอบ** — ไม่ตัดสินจากผลครั้งเดียว
2. **ต้องมี warmup** — JIT ต้องเรียนรู้ก่อนจึงจะ compile
3. **ต้องดู workload จริง** — micro benchmark ≠ production performance
4. **YJIT/ZJIT ไม่ได้ทำให้ทุกอย่างเร็วขึ้นอัตโนมัติ**
5. **CPU-bound hot path ได้ประโยชน์จาก JIT มากที่สุด**
6. **Memory usage สำคัญพอๆ กับ speed**
7. **Demo benchmark ใช้เพื่อสอน concept ไม่ใช่ตัดสิน production**
