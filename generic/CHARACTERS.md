# دليل شخصيات عالم «حمار شغل» (Characters Bible)

يضم هذا الملف **الشخصيات المتكررة** التي تنتمي للعالم العام للقناة (تُستخدم كمرجع ثابت في كل الحلقات).  
> **قاعدة مهمة:** العناصر الخاصة بحلقة واحدة فقط (مثل: **صنم "AI" الحجري** في الحلقة 001) لا تُوضع هنا، بل توضع داخل مجلد `assets/` الخاص بتلك الحلقة فقط.

---

## جدول الشخصيات المعتمد

| المعرّف (`id`) | الاسم | الدور في المكتب | الصورة المرجعية الفردية | الوصف الدقيق (Prompt Snippet) |
| :--- | :--- | :--- | :--- | :--- |
| `donkey_worker` | **حمار شغل** | البطل / الموظف المطحون | [`characters/donkey_worker.jpg`](characters/donkey_worker.jpg)<br>[`characters/donkey_worker_papers.jpg`](characters/donkey_worker_papers.jpg) | `tired thin grey donkey shaded with rough grey crayon and black ink outlines, one upright ear and one floppy bent ear with light pink inner ears, messy black hair tuft and short black mane, white oval muzzle with two nostrils, droopy half-closed tired eyes with dark eyebags, light-blue teardrop sweat drops, small black hooves` |
| `donkey_elder` | **الحمار العجوز** | المبرمج المخضرم / السينيور | [`characters/donkey_elder.jpg`](characters/donkey_elder.jpg) | `elderly grey donkey matching the exact base donkey design (grey crayon fur, one upright ear and one floppy pink-lined ear, white muzzle, black hooves), aged with a messy sketchy white beard, small round black-ink spectacles/glasses, slightly hunched posture, holding a simple brown wooden walking cane` |
| `owl_tech` | **البومة (مدير التقنية)** | CTO / التقنية | [`characters/owl_tech.jpg`](characters/owl_tech.jpg) | `round brown cartoon owl with rough black ink outlines, giant wide-eyed black-outlined eyes, small yellow beak, sketchy brown crayon feathers with U-marked tan belly, tiny stick feet` |
| `squirrel_finance` | **السنجاب (مدير المالية)** | Finance / الفلوس | [`characters/squirrel_finance.jpg`](characters/squirrel_finance.jpg) | `intense orange cartoon squirrel shaded in sketchy orange crayon with black ink outlines, huge fluffy curled orange tail, round ears, sharp eyebrows` |
| `lion_boss` | **الأسد (المدير)** | Boss / الإدارة | [`characters/lion_boss.jpg`](characters/lion_boss.jpg) | `bossy yellow cartoon lion with spiky orange crayon mane, small tilted yellow crown on top of his head, stern frowning face, yellow body and tail with orange tuft` |
| `monkey_hr` | **القرد (الموارد البشرية)** | HR / الخصومات والشكاوى | [`characters/monkey_hr.jpg`](characters/monkey_hr.jpg) | `cheeky brown cartoon monkey shaded in brown crayon with black ink outlines, light tan muzzle and inner ears, wide toothy grin, long curled tail` |
| `turtle_legal` | **السلحفاة (الشؤون القانونية)** | Legal / التعطيل والروتين | [`characters/turtle_legal.jpg`](characters/turtle_legal.jpg) | `lazy green cartoon turtle with sleepy half-closed eyes, green crayon body and shell wrapped in tangled red crayon scribbles (red tape)` |

---

## كيف أستخدم هذا الملف في أي حلقة جديدة؟

1. اختر الشخصيات المطلوبة للمشهد من الجدول أعلاه (مثلاً: `donkey_worker` + `lion_boss`).
2. أرفق **صورهم الفردية** من `generic/characters/` مع برومبت المشهد (أو في **Elements** إذا كنت تستخدم Kling AI).
3. انسخ **`Prompt Snippet`** الخاص بكل شخصية مع **`Master Style Prompt`** الموجود في [`STYLE_BIBLE.md`](STYLE_BIBLE.md) لضمان تطابق الرسم بنسبة عالية.
