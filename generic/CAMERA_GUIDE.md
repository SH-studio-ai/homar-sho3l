# دليل حركات الكاميرا والاسكتش اليدوي (Camera Movements & Sketch-to-Storyboard Guide)

هذا الدليل هو المرجع الدائم لقناة **«حمار شغل»** لتوجيه حركة الكاميرا بدقة في أدوات توليد الفيديو (Kling / Veo / Gemini Omni / Runway) ولاستخدام **الاسكتش اليدوي البسيط (Scratch Sketch)** بجانب القصة المكتوبة كمرجع مباشر للذكاء الاصطناعي.

---

## 1. القاعدة الذهبية لوصف حركة الكاميرا (4-Part Camera Formula)

أدوات توليد الفيديو تتجاهل الكلمات العامة مثل `"cinematic camera"` أو `"cool camera move"`. بدلاً منها، استخدم دائماً هذه الصيغة من **4 أجزاء**:

> **`[1. حجم اللقطة Shot Size]` + `[2. اتجاه الحركة Movement]` + `[3. السرعة والإحساس Speed & Feel]` + `[4. نقطة البداية ← الهدف Start → End Target]`**

### الفرق بين وصف ضعيف ووصف احترافي:
- ❌ **ضعيف (الكاميرا لا تتحرك تقريباً):** `Cinematic camera showing the donkey working and the boss entering.`
- ✅ **قوي (حركة واضحة وسلسة):** `Medium wide shot, slow smooth dolly push-in gliding past the stacked papers toward the tired grey donkey's face, then a fast whip-pan right to reveal the angry crowned lion boss standing over him.`

---

## 2. قاموس حركات الكاميرا الجاهزة (Camera Presets Dictionary)

يمكنك نسخ البرومبت مباشرةً أو كتابة `camera_preset` في `episode.json` وسيقوم سكربت `compile_prompts.ps1` بدمجه تلقائياً:

| المعرّف (`camera_preset`) | رمز الاسكتش | المعنى والاستخدام الكوميدي | وصف الكاميرا الجاهز للذكاء الاصطناعي (Prompt Snippet) |
| :--- | :---: | :--- | :--- |
| `dolly_push_in` | `⊕` | **تقريب تدريجي (Push-In):** لبناء التوتر أو التركيز على تعبير وجه الحمار وهو يتعرق. | `Medium shot, slow smooth dolly push-in moving steadily closer toward the main character's face with subtle foreground parallax.` |
| `pull_back_reveal` | `⊖` | **تراجع للخلف (Pull-Back Reveal):** لكشف مفاجأة ضخمة خلف الشخصية (مثل جبل ورق أو وحش). | `Starts on a tight close-up, then executes a fast smooth cinematic pull-back revealing the full scene and massive surprise behind the character.` |
| `low_angle_crane_up` | `↑` | **صعود من أسفل لأعلى (Low-Angle Crane-Up):** لإعطاء إحساس بالضخامة والرهبة (مثل صعود صنم AI). | `Low-angle wide shot starting at desk level, dramatic crane-up tilt sweeping upward to emphasize the towering monumental scale.` |
| `high_angle_crane_down` | `↓` | **نزول من أعلى لأسفل (High-Angle Crane-Down):** لإظهار الشخصيات صغيرة وضعيفة ومرعوبة. | `High-angle shot starting high above, slow ominous crane-down gliding smoothly downward onto the small trembling characters below.` |
| `whip_pan_reaction` | `↺` | **التفاف خاطف (Whip-Pan):** انتقال مفاجئ سريع لردة فعل كوميدية (مثلاً: المدير غاضب فجأة). | `Starts on the first character, then snaps with a fast comedic whip-pan directly onto the reacting character with sharp comic timing.` |
| `handheld_quake` | `⚡` | **اهتزاز زلزال / صدمة (Handheld Shake):** للانفجارات، التشققات، أو الصراخ العنيف. | `Intense handheld earthquake camera shake with frantic vibration, impact recoil, and sudden kinetic energy.` |
| `track_side` | `→` / `←` | **تتبّع جانبي (Side Tracking):** لملاحقة الشخصية وهي تمشي أو تجري عبر الفراغ الأبيض. | `Side-view medium shot, smooth lateral tracking camera gliding alongside the character as they move across the pure white void.` |
| `static_comedy_hold` | `▣` | **لقطة ثابتة للقفلة (Static Punchline Hold):** لتثبيت الكادر وترك حركة الشخصية الكوميدية تسرق الأنظار. | `Locked-off static medium shot holding completely steady on the comedic punchline while characters animate expressively.` |
| `orbit_dramatic` | `⟳` | **دوران جزئي حول الشخصية (Dramatic Arc):** للحظة إدراك أو فكرة عبقرية/كارثية. | `Medium shot, slow smooth 30-degree curved camera arc orbiting gently around the character while keeping 2D hand-drawn crayon lines crisp.` |

---

## 3. أمثلة جاهزة للتطبيق على عالم «حمار شغل»

### مثال 1: بناء التوتر في المكتب (`dolly_push_in`)
> `Medium wide shot, slow smooth dolly push-in gliding past the tall stacks of papers toward the tired grey donkey's exhausted face as his hooves hammer the keyboard faster and blue sweat drops fly.`

### مثال 2: كشف مفاجأة كوميدية (`pull_back_reveal`)
> `Close-up on the tired grey donkey smiling proudly after finishing one single paper, then a fast smooth pull-back revealing a gigantic mountain of 1,000 more paper stacks towering behind his desk.`

### مثال 3: دمج حركتين في مشهد واحد مدته 10 ثوانٍ (Timestamps)
> `[0-4s] Slow dolly push-in on the elderly donkey shouting angrily and banging his cane on the white floor.`
> `[4-7s] Quick upward tilt toward the empty white space above the stone "AI".`
> `[7-10s] Smooth pull-back showing the elderly donkey dropping his cane and collapsing completely flat on his belly.`

---

## 4. كيف ترسم اسكتش سريع (Scratch Sketch) وتستخدمه كمرجع بجانب القصة المكتوبة؟

لست بحاجة لإتقان الرسم! يمكنك رسم **اسكتش بدائي جداً (دوائر + خطوط + أسهم)** على ورقة وتصويرها بالموبايل، أو على iPad / Paint / Excalidraw باستخدام القالب الفارغ [`templates/sketch_frame_9x16.png`](templates/sketch_frame_9x16.png).

### خطوات العمل (Sketch + Storyboard → AI):
1. **ارسم اسكتش المشهد السريع:**
   - ارسم مكان كل شخصية كـ **دائرة أو Stick Figure** واكتب اسمها بجانبها (مثلاً: `Donkey`, `Lion Boss`, `Desk`).
   - ارسم **مربعاً منقطاً** واكتب داخله `[ARABIC TEXT]` أو `[TIMER]` إذا كنت ستضع نصاً عربياً في المونتاج حتى يترك الذكاء الاصطناعي هذا المكان أبيض فارغاً.
   - ارسم **سهم حركة الكاميرا** من الجدول أعلاه (`⊕`، `⊖`، `↑`، `↓`، `→`، `⚡`).
2. **احفظ الاسكتش داخل مجلد الحلقة:**
   - مثلاً: `videos/002_daily_standup/sketches/scene1_sketch.jpg`
3. **اربطه داخل `episode.json` و `STORYBOARD.md`:**
   - أضف `"sketch": "sketches/scene1_sketch.jpg"` و `"camera_preset": "dolly_push_in"` في المشهد.
4. **شغّل مُجمّع البرومبتات التلقائي:**
   ```powershell
   .\compile_prompts.ps1 -Episode "002_daily_standup"
   ```
   سيقوم السكربت تلقائياً بتوليد برومبتين جاهزين لكل مشهد داخل `build/compiled_prompts.md`:
   - **الخطوة 1 (Sketch → Finished Keyframe):** يخبر الذكاء الاصطناعي أن يأخذ **التكوين وأماكن الشخصيات فقط** من `scene1_sketch.jpg` ويستبدل الرسوم البدائية والأسهم بالشخصيات النهائية الدقيقة من `generic/characters/*.jpg` على خلفية بيضاء صافية `#FFFFFF`!
   - **الخطوة 2 (Finished Keyframe → Video):** يجمع لك وصف حركة الكاميرا + توقيت المشهد + الصوت + قواعد الستايل لتنسخه مباشرةً في Kling / Veo / Gemini Omni / Runway.
