# الدليل البصري العام للقناة (World & Art Style Bible)

كل حلقة جديدة في قناة **«حمار شغل»** تلتزم بهذه القواعد الثابتة لضمان هوية بصرية موحدة 100%.

---

## 1. القواعد البصرية الصارمة (Visual Rules)

1. **الخلفية:** بيضاء صافية تماماً (`#FFFFFF`) — بدون طاولة خشبية، بدون حواف ورقية، بدون أقلام ملونة مبعثرة حول الإطار، وبدون ظلال خلفية.
2. **التحديد (Outlines):** خطوط حبر أسود خشنة غير مثالية (`Rough Hand-Drawn Black Ink Outlines`).
3. **التلوين (Shading):** تلوين يدوي غير منتظم بأقلام التلوين الشمعية والخشبية (`Crayon & Colored Pencil Sketchy Shading`) بضربات مائلة ظاهرة، وأسلوب أنيميشن السبورة البيضاء (`Minimalist Whiteboard Animation`).
4. **الممنوعات:**
   - ممنوع 3D (`No 3D rendering`).
   - ممنوع الخامات الواقعية (`No realistic textures`).
   - ممنوع كتابة النصوص العربية مباشرةً داخل أدوات توليد الفيديو/الصور (يتم تركيب النصوص العربية والمؤقتات يدوياً أو عبر سكربت المونتاج لضمان سلامة الخط العربي).

---

## 2. برومبت تثبيت الستايل (Master Style Prompt)

يُنسخ هذا النص في بداية كل برومبت صور أو فيديو:

```text
2D hand-drawn crayon and colored pencil sketch animation on a pure solid white background (#FFFFFF), rough black ink outlines, imperfect sketchy shading, minimalist whiteboard animation style, matching the exact character designs from the attached reference images, no 3D rendering, no realistic textures, no wooden table, no paper borders.
```

---

## 3. إعدادات الإخراج القياسية للقناة (Channel Defaults)

| النوع | الأبعاد | الدقة | معدل الإطارات | الاستخدام |
| :--- | :--- | :--- | :--- | :--- |
| **Shorts / Reels / TikTok (الافتراضي)** | `9:16` | `1080x1920` | `30 fps` | المقاطع القصيرة السريعة (15–60 ثانية) |
| **YouTube Horizontal (اختياري)** | `16:9` | `1920x1080` | `30 fps` | الحلقات الكاملة الطويلة |

---

## 4. مرجع العالم الكامل (Full World Reference)
- الخريطة البصرية لعالم المكتب: [`world/office_world_map.jpg`](world/office_world_map.jpg)
- *(ملاحظة: عند استخدام `office_world_map.jpg` كمرجع، أضف دائماً في البرومبت: "pure white void background, NO wooden table, NO crayons around the paper, NO Arabic labels".)*
