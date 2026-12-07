# الحلقة <NNN>: <عنوان الحلقة بالعربي>

- **المعرّف:** `<NNN_episode_slug>`
- **الأبعاد المستهدفة:** `9:16` (`1080x1920`, `30 fps`) *(أو `16:9` لليوتيوب الأفقي)*
- **الفكرة الأساسية (Hook & Punchline):**
  - **البداية (Hook):** ...
  - **التصعيد:** ...
  - **القفلة الكوميدية (Punchline):** ...

---

## الشخصيات المشاركة (من `../../generic/characters/`)
- `donkey_worker` — حمار شغل
- `<أضف باقي الشخصيات من generic/CHARACTERS.md>`

## العناصر الخاصة بهذه الحلقة فقط (`assets/`)
- `assets/<prop_name>.jpg` — <وصف أي عنصر خاص بالحلقة>

---

## لوحة القصة والاسكتشات (Storyboard + Scratch Sketches)

> **نصيحة:** يمكنك رسم اسكتش بدائي (Stick Figures + أسهم الكاميرا من [`generic/CAMERA_GUIDE.md`](../../generic/CAMERA_GUIDE.md)) وحفظه داخل `sketches/` ثم تشغيل `.\compile_prompts.ps1 -Episode "<NNN_episode_slug>"` لتوليد كل البرومبتات الجاهزة تلقائياً.

| المشهد | الاسكتش اليدوي (اختياري) | Keyframe النهائي | حركة الكاميرا (`camera_preset`) | المدة |
| :---: | :--- | :--- | :--- | :---: |
| **1** | `sketches/scene1_sketch.jpg` | `scenes/scene1.jpg` | `dolly_push_in` (`⊕`) | `10s` |
| **2** | `sketches/scene2_sketch.jpg` | `scenes/scene2.jpg` | `whip_pan_reaction` (`↺`) | `10s` |
| **3** | `sketches/scene3_sketch.jpg` | `scenes/scene3.jpg` | `pull_back_reveal` (`⊖`) | `10s` |

---

### المشهد 1: <عنوان المشهد> (`0s – 10s`)
- **الشخصيات:** `donkey_worker`
- **الاسكتش اليدوي:** `sketches/scene1_sketch.jpg` *(اختياري — يُستخدم لتحديد أماكن الشخصيات والتكوين)*
- **صورة المشهد المولّدة:** `scenes/scene1.jpg`
- **حركة الكاميرا:** `dolly_push_in` — *(أضف ملاحظة مخصصة مثل: يبدأ من المكتب ويقترب من وجه الحمار)*
- **النصوص العربية (تُركّب في المونتاج):** —
- **الصوت (Voice / SFX):** ...
- **وصف المشهد (Action):**
  > ...

### المشهد 2: <عنوان المشهد> (`10s – 20s`)
- **الشخصيات:** ...
- **الاسكتش اليدوي:** `sketches/scene2_sketch.jpg`
- **صورة المشهد المولّدة:** `scenes/scene2.jpg`
- **حركة الكاميرا:** `whip_pan_reaction`
- **النصوص العربية (تُركّب في المونتاج):** ...
- **الصوت (Voice / SFX):** ...
- **وصف المشهد (Action):**
  > ...

### المشهد 3: <عنوان المشهد — القفلة> (`20s – 30s`)
- **الشخصيات:** ...
- **الاسكتش اليدوي:** `sketches/scene3_sketch.jpg`
- **صورة المشهد المولّدة:** `scenes/scene3.jpg`
- **حركة الكاميرا:** `pull_back_reveal`
- **النصوص العربية (تُركّب في المونتاج):** ...
- **الصوت (Voice / SFX):** ...
- **وصف المشهد (Action):**
  > ...

---

## المخرج النهائي
- `output/<NNN_episode_slug>_9x16.mp4`
