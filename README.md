# حمار شغل (Homar Sho3'l) — AI Monolith Short 🫏🪨

مشروع إنتاج فيلم كرتوني كوميدي ساخر (9:16 شورتس / ريلز / تيك توك) لقناة **«حمار شغل»**، مرسوم بأسلوب الرسم اليدوي بأقلام التلوين الشمعية والخشبية مع التحديد بالحبر الأسود على خلفية بيضاء صافية.

---

## 1. الدليل البصري وتثبيت الستايل (Art Style Bible)

للحفاظ على هوية بصرية موحّدة في كل الصور ومقاطع الفيديو المولّدة، يجب الالتزام دائماً بالقواعد التالية:

- **الخلفية:** بيضاء صافية تماماً (`#FFFFFF`) بلا حواف ورقية، بلا طاولة خشبية، بلا أقلام تلوين مبعثرة حول الإطار، وبلا تدرجات رمادية.
- **الخطوط والتحديد:** خطوط حبر أسود خشنة غير مثالية (Rough Hand-Drawn Black Ink Outlines) بطابع أنيميشن السبورة البيضاء (`Minimalist Whiteboard Animation`).
- **التلوين والتظليل:** تظليل يدوي غير منتظم بأقلام التلوين الشمعية والخشبية (`Crayon & Colored Pencil Sketchy Shading`) بضربات مائلة ظاهرة.
- **الممنوعات:** ممنوع أي رندر ثلاثي الأبعاد (`No 3D rendering`)، ممنوع الخامات الواقعية (`No realistic textures`)، ممنوع الإضاءة الفوتوغرافية أو الضبابية السينمائية.

### برومبت تثبيت الستايل (Master Style Prompt)
*(يُضاف في إعدادات الستايل أو في بداية كل برومبت صور/فيديو)*:

```text
2D hand-drawn crayon and colored pencil sketch animation on a pure solid white background, rough black ink outlines, imperfect sketchy shading, minimalist whiteboard animation style, matching the exact character design of the tired grey donkey with long ears and sweat drops, and the office animal characters (owl, lion, monkey, squirrel, turtle), no 3D rendering, no realistic textures.
```

---

## 2. دليل الشخصيات (Character Bible)

| الشخصية | الدور في المكتب | الوصف البصري الدقيق (للمحافظة على الثبات) | الصور المرجعية |
| :--- | :--- | :--- | :--- |
| **حمار شغل (The Tired Grey Donkey)** | الموظف المطحون / البطل | حمار رمادي نحيف وطويل ملوّن بضربات قلم شمعي رمادي خشنة ومحدد بحبر أسود؛ **أذن يسرى واقفة وأذن يمنى مطوية/متدلية** بداخل وردي فاتح؛ خصلة شعر سوداء مبعثرة بين الأذنين وعُرف أسود قصير خلف الرقبة؛ خطم (أنف) بيضاوي أبيض بفتحتي أنف سوداوين؛ عيون متعبة نصف مغلقة بهالات سوداء وحواجب حزينة مائلة؛ قطرات عرق زرقاء فاتحة حول رأسه؛ حوافر سوداء صغيرة. | [`references/ref_donkey_standing.jpg`](references/ref_donkey_standing.jpg)<br>[`references/ref_donkey_papers.jpg`](references/ref_donkey_papers.jpg) |
| **الحمار العجوز (The Elderly Donkey)** | المبرمج المخضرم / السينيور | نفس تصميم «حمار شغل» بالضبط (الفراء الرمادي الشمعي، الأذن الواقفة والأخرى المطوية باللون الوردي الداخلي، الخطم الأبيض، الحوافر السوداء) مع إضافة **لحية بيضاء مبعثرة مرسومة يدوياً، نظارة طبية دائرية رفيعة بالحبر الأسود، انحناءة خفيفة بالظهر، وعكاز خشبي بني**. | [`scenes/scene4a_elder_shouting.jpg`](scenes/scene4a_elder_shouting.jpg)<br>[`scenes/scene4b_elder_defeated.jpg`](scenes/scene4b_elder_defeated.jpg) |
| **البومة (Owl)** | مدير التقنية (CTO / Tech) | بومة بنية مستديرة مرسومة بأقلام تلوين بنية خشنة مع عيون واسعة جداً وتفاصيل ريش بسيطة بالحبر الأسود. | [`references/ref_office_animals.jpg`](references/ref_office_animals.jpg) |
| **السنجاب (Squirrel)** | مدير المالية (Finance) | سنجاب برتقالي ملوّن بالشمع بذيل كثيف ملتف ضخم وتعبيرات حادة/متوترة. | [`references/ref_office_animals.jpg`](references/ref_office_animals.jpg) |
| **الأسد (Lion)** | المدير (The Boss) | أسد أصفر بلبدة برتقالية شائكة مرسومة بضربات شمعية دائرية و**تاج أصفر صغير** فوق رأسه؛ عادةً غاضب أو متفاجئ بشدة. | [`references/ref_office_animals.jpg`](references/ref_office_animals.jpg) |
| **القرد (Monkey)** | الموارد البشرية (HR) | قرد بني بابتسامة عريضة ساخرة وذيل طويل ملتف، يتحول وجهه للرعب في مشاهد الـ AI. | [`references/ref_office_animals.jpg`](references/ref_office_animals.jpg) |
| **السلحفاة (Turtle)** | الشؤون القانونية (Legal) | سلحفاة خضراء كسولة بصدفة خضراء عليها خيوط حمراء متشابكة (`Red Tape`) وعلامات نوم (`ZZZ`). | [`references/ref_office_animals.jpg`](references/ref_office_animals.jpg) |
| **صنم «AI» الحجري (Stone AI Monolith)** | الإله الحجري العملاق | كتل حجرية رمادية ضخمة خشنة ومشقّقة مكدّسة لتشكّل حرفي **`AI`** العملاقين مثل صنم أثري قديم، ملوّنة بتظليل رمادي شمعي مائل وشقوق حبر أسود، تُلقي بظل رمادي كثيف فوق المكاتب. | [`assets/asset_stone_ai.jpg`](assets/asset_stone_ai.jpg) |

---

## 3. القصة المصورة وبرومبتات المشاهد (Storyboard & Prompts)

### المشهد 1: العمل بجد وإبداع في الفراغ الأبيض
- **الصورة المرجعية المولّدة (9:16):** [`scenes/scene1_working.jpg`](scenes/scene1_working.jpg)
- **برومبت المشهد الأساسي:**
  > 2D hand-drawn crayon and ink sketch animation on a pure white void background. The tired grey donkey sits at his wooden desk surrounded by stacks of paper, typing rapidly and working hard alongside his animal coworkers (an owl, a squirrel, a monkey, and a lion) at their desks. Colorful little confetti scribbles and creative sparkles float around them as they work enthusiastically. Rough colored pencil shading, black ink lines, static medium wide shot.
- **برومبت الفيديو السينمائي (10s I2V):** متوفر في [`build/omni/req_clip1.json`](build/omni/req_clip1.json)

### المشهد 2: اهتزاز الأرض وصعود "AI" كإله حجري
- **الصورة المرجعية المولّدة (9:16):** [`scenes/scene2_ai_erupting.jpg`](scenes/scene2_ai_erupting.jpg)
- **برومبت المشهد الأساسي:**
  > 2D hand-drawn crayon and ink sketch animation on a pure white background. Suddenly, the white floor shakes violently with sketchy black motion lines. Massive, heavy rough-hewn grey stone blocks erupt upward from the ground, forming giant towering stone letters spelling "AI" like a monolithic ancient idol. Dramatic sketchy shadows cast over the office desks, the grey donkey and the animal coworkers freeze in shock looking up at the giant stone "AI".
- **برومبت الفيديو السينمائي (10s Start→End Transition من المشهد 1 إلى المشهد 2):** متوفر في [`build/omni/req_clip2.json`](build/omni/req_clip2.json)

### المشهد 3: الانبطاح والخوف أمام الكمبيوتر
- **الصورة المرجعية المولّدة (9:16):** [`scenes/scene3_prostrating.jpg`](scenes/scene3_prostrating.jpg)
- **برومبت المشهد الأساسي:**
  > 2D hand-drawn crayon and ink sketch animation on a pure white background. All the office characters, led by the grey donkey, are lying flat on their stomachs (prostrating) on the white floor in extreme fear and panic, trembling with sketchy sweat drops flying off their heads. While lying flat on the ground, they nervously reach up to type on their computer keyboards in front of the towering stone "AI" monument.
- **برومبت الفيديو السينمائي (10s I2V):** متوفر في [`build/omni/req_clip3.json`](build/omni/req_clip3.json)

### المشهد 4: دخول العجوز وظهور مؤقت «ميعاد التسليم» ثم الهزيمة
- **صور المشهد المولّدة (9:16):**
  - الجزء الأول (الغضب والصراخ): [`scenes/scene4a_elder_shouting.jpg`](scenes/scene4a_elder_shouting.jpg)
  - الجزء الثاني (الهزيمة وسقوط العكاز والانبطاح): [`scenes/scene4b_elder_defeated.jpg`](scenes/scene4b_elder_defeated.jpg)
- **برومبت المشهد الأساسي:**
  > 2D hand-drawn crayon and ink sketch animation on a pure white background. An elderly grey donkey with a white beard, glasses, and a walking cane enters the scene, looking at the prostrating workers and shouting angrily with speech lines while saying in Arabic: "اقروا الكود! اقروا الكود!". Suddenly, a giant glowing red hand-drawn digital countdown timer appears directly above the stone "AI" with bold Arabic text reading "ميعاد التسليم" ticking down rapidly. The elderly donkey's expression instantly turns to pure sadness and defeat, dropping his cane and collapsing flat on his stomach on the floor next to the others.
- **برومبت الفيديو السينمائي (10s Start→End Transition من `scene4a` إلى `scene4b`):** متوفر في [`build/omni/req_clip4.json`](build/omni/req_clip4.json)

---

## 4. هيكل المشروع والملفات (Repository Structure)

```text
homar_sho3l/
├── README.md                          # دليل الشخصيات، الستايل، والبرومبتات (هذا الملف)
├── homar_sho3l_ai_short_9x16.mp4      # الفيديو النهائي المجمع (1080x1920, 30fps, 26.4s + SFX + Arabic)
├── references/                        # الصور المرجعية الأصلية للشخصيات
│   ├── ref_donkey_standing.jpg        # حمار شغل واقف
│   ├── ref_donkey_papers.jpg          # حمار شغل مع ورق وقهوة
│   └── ref_office_animals.jpg         # جميع موظفي المكتب (بومة، سنجاب، أسد، قرد، سلحفاة، حمار)
├── scenes/                            # صور المشاهد المولّدة بأبعاد 9:16 (جاهزة كـ Keyframes لأدوات الفيديو)
│   ├── scene1_working.jpg
│   ├── scene2_ai_erupting.jpg
│   ├── scene3_prostrating.jpg
│   ├── scene4a_elder_shouting.jpg
│   └── scene4b_elder_defeated.jpg
├── assets/                            # عناصر مساعدة معزولة للتحريك والتركيب
│   ├── asset_stone_ai.jpg             # كتلة "AI" الحجرية معزولة على خلفية بيضاء
│   └── scene3_raw.jpg                 # النسخة الأولية قبل توحيد شكل حجر AI
└── build/                             # سكربتات التصيير، المؤثرات الصوتية، وطلبات Gemini Omni Flash
    ├── produce_video.ps1              # سكربت C#/.NET + FFmpeg لتوليد المؤثرات والنصوص العربية والفيديو
    ├── prepare_scene3_and_test.ps1    # سكربت ضبط المشهد الثالث واختبار الخط العربي
    ├── soundtrack.wav                 # ملف المؤثرات الصوتية الكامل (44.1kHz Stereo)
    └── omni/                          # ملفات طلبات توليد الفيديو السينمائي (Gemini Omni 1.2 Flash)
        ├── run_clip.ps1
        ├── req_clip1.json
        ├── req_clip2.json
        ├── req_clip3.json
        └── req_clip4.json
```

---

## 5. ملاحظات الإنتاج والمونتاج (Arabic & SFX Production Tips)

1. **النصوص العربية (`اقروا الكود!` و `ميعاد التسليم`):**
   - يُفضّل دائماً توليد الفيديو في أدوات الذكاء الاصطناعي **بدون نصوص عربية مرسومة** (مع ترك أعلى 22% فوق حجر `AI` أبيض فارغ)، ثم تركيب فقاعة الصراخ والمؤقت الرقمي الأحمر المرسوم يدوياً في المونتاج (أو عبر [`build/produce_video.ps1`](build/produce_video.ps1)) لضمان عدم انعكاس أو تشوّه الحروف العربية.
2. **توليد حركة سينمائية كاملة للشخصيات (40 ثانية):**
   - استخدم الصور الموجودة في `scenes/` كـ **Start / End Keyframes** في **Gemini Omni 1.2 Flash** (باستخدام `build/omni/run_clip.ps1` بعد تفعيل Paid Tier على مفتاح `GEMINI_API_KEY`) أو **Kling AI / Veo / Runway**:
     - `Clip 1 (10s)`: Start = `scene1_working.jpg`
     - `Clip 2 (10s)`: Start = `scene1_working.jpg` ← End = `scene2_ai_erupting.jpg`
     - `Clip 3 (10s)`: Start = `scene3_prostrating.jpg`
     - `Clip 4 (10s)`: Start = `scene4a_elder_shouting.jpg` ← End = `scene4b_elder_defeated.jpg`
3. **المؤثرات الصوتية (SFX):**
   - صوت كتابة حيوي ورنات خفيفة (المشهد 1) ← زلزال وتكسّر صخور وارتطام ضخم (المشهد 2) ← كتابة متوترة وارتجاف وقطرات عرق (المشهد 3) ← صراخ «اقروا الكود!» + دقات ساعة سريعة `Tick-Tock` وإنذار + سقوط العكاز والترومبون الحزين (المشهد 4).
