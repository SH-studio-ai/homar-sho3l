# حمار شغل (Homar Sho3'l) — AI Animation Channel Studio 🫏🎬

مشروع واستوديو إنتاج قناة **«حمار شغل»** للأفلام الكرتونية الكوميدية القصيرة (`9:16` Shorts/Reels/TikTok مع دعم `16:9` YouTube)، مبني بهيكل قابل لإعادة الاستخدام يفصل **العالم والشخصيات الثابتة (`generic/`)** عن **حلقات الفيديو الفردية (`videos/`)**.

---

## 1. هيكل المشروع القابل لإعادة الاستخدام (Channel Architecture)

```text
homar_sho3l/
├── README.md                          # دليل القناة السريع (هذا الملف)
├── new_episode.ps1                    # سكربت إنشاء مجلد حلقة جديدة تلقائياً (002, 003, ...)
├── compile_prompts.ps1                # مُجمّع البرومبتات التلقائي (اسكتش + شخصيات + حركة كاميرا)
│
├── generic/                           # 🌍 الأصول المشتركة لكل الحلقات (World & Cast)
│   ├── STYLE_BIBLE.md                 # قواعد الستايل اليدوي + برومبت تثبيت الستايل
│   ├── CHARACTERS.md                  # تعريف جميع الشخصيات الثابتة ودورها ووصفها
│   ├── characters.json                # بيانات الشخصيات بصيغة JSON للأتمتة والسكربتات
│   ├── CAMERA_GUIDE.md                # دليل حركات الكاميرا + شرح رسم الاسكتش اليدوي كمرجع
│   ├── camera_presets.json            # قوالب حركات الكاميرا الجاهزة للذكاء الاصطناعي
│   ├── templates/
│   │   └── sketch_frame_9x16.png      # قالب فارغ (9:16) لرسم اسكتشات المشاهد السريعة
│   ├── world/
│   │   └── office_world_map.jpg       # الصورة المرجعية الكاملة لعالم المكتب
│   └── characters/                    # صورة مرجعية فردية نظيفة (#FFFFFF) لكل شخصية:
│       ├── donkey_worker.jpg          # حمار شغل (البطل)
│       ├── donkey_worker_papers.jpg   # حمار شغل مع الورق والقهوة
│       ├── donkey_elder.jpg           # الحمار العجوز (السينيور)
│       ├── owl_tech.jpg               # البومة (مدير التقنية)
│       ├── squirrel_finance.jpg       # السنجاب (مدير المالية)
│       ├── lion_boss.jpg              # الأسد (المدير)
│       ├── monkey_hr.jpg              # القرد (الموارد البشرية)
│       └── turtle_legal.jpg           # السلحفاة (الشؤون القانونية)
│
└── videos/                            # 🎞️ مجلدات الحلقات المستقلة
    ├── _template/                     # قالب جاهز لأي حلقة جديدة (STORYBOARD.md + episode.json)
    └── 001_ai_monolith/               # الحلقة 001: صنم الـ AI وميعاد التسليم
        ├── STORYBOARD.md              # القصة المصورة وبرومبتات المشاهد للحلقة 001
        ├── episode.json               # توصيف المشاهد بالـ JSON (كاميرا، شخصيات، صوت، نصوص)
        ├── assets/                    # عناصر خاصة بالحلقة 001 فقط (مثل حجر AI)
        │   ├── asset_stone_ai.jpg
        │   └── scene3_raw.jpg
        ├── scenes/                    # Keyframes المشاهد (9:16)
        ├── audio/                     # المؤثرات الصوتية / التعليق الصوتي
        ├── build/                     # سكربتات التصيير وطلبات AI Video
        └── output/
            └── homar_sho3l_ai_short_9x16.mp4
```

---

## 2. قاعدة الفصل الذهبية (لماذا هذا الهيكل؟)

- **`generic/` (الثوابت):** أي شخصية متكررة أو مرجع عالمي للمكتب يعيش هنا بصورته الفردية النظيفة على خلفية بيضاء (`#FFFFFF`)، حتى تُرفق صورهم في أي حلقة قادمة بدون تغيّر في الشكل.
- **`videos/<NNN_slug>/` (الحلقات):** كل حلقة لها مجلدها المستقل يحتوي على قصتها (`STORYBOARD.md` + `episode.json`) وعناصرها الخاصة بها فقط (`assets/` مثل **صنم "AI" الحجري** في الحلقة 001 لأنه يخص تلك الحلقة وليس شخصية دائمة).

---

## 3. كيف تبدأ الحلقة رقم 2 (والحلقات القادمة) في 10 ثوانٍ؟

شغّل الأمر التالي في PowerShell من جذر المشروع:

```powershell
.\new_episode.ps1 -Slug "daily_standup_meeting" -TitleAr "اجتماع الصباح اليومي" -AspectRatio "9:16"
```

سيتم إنشاء المجلد `videos/002_daily_standup_meeting/` جاهزاً بملفات `STORYBOARD.md` و`episode.json` والمجلدات الفرعية (`scenes/`, `assets/`, `clips/`, `audio/`, `build/`, `output/`).

---

## 4. روابط سريعة
- قواعد الستايل وبرومبت التثبيت: [`generic/STYLE_BIBLE.md`](generic/STYLE_BIBLE.md)
- قاموس الشخصيات وصورها الفردية: [`generic/CHARACTERS.md`](generic/CHARACTERS.md)
- دليل حركات الكاميرا والاسكتش اليدوي: [`generic/CAMERA_GUIDE.md`](generic/CAMERA_GUIDE.md)
- قالب رسم الاسكتش السريع (9:16): [`generic/templates/sketch_frame_9x16.png`](generic/templates/sketch_frame_9x16.png)
- الحلقة 001 (القصة والملفات): [`videos/001_ai_monolith/STORYBOARD.md`](videos/001_ai_monolith/STORYBOARD.md)
