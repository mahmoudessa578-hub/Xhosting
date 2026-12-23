# ᴿᴱˣ Hosting — Railway

## التشغيل
- `Procfile` لتشغيل التطبيق عبر Gunicorn.
- `railway.toml` لإعداد Railway.
- `requirements.txt` يتضمن متطلبات لوحة الاستضافة.
- ملفات المستخدمين والمشاريع تحفظ تحت `DATA_DIR` عند توفره.

## VPS Tunnels
صفحة `/<server_id>/cloud` هي صفحة **VPS** وتوفر مزودين مستقلين لكل مشروع:

### Cloudflare Quick Tunnel
Cloudflare يعمل بدون API Token وبدون Account ID وبدون Zone ID وبدون نطاق مخصص.

عند التشغيل يستخدم النظام:

`cloudflared tunnel --no-autoupdate --loglevel info --url http://127.0.0.1:<PORT>`

ثم يلتقط الرابط العشوائي الذي يصدره Cloudflare:

`https://<random-name>.trycloudflare.com`

الرابط مؤقت وقد يتغير عند إيقاف/إعادة تشغيل الـTunnel. Quick Tunnels مخصصة للتجارب والتطوير وليست رابطًا ثابتًا للإنتاج، ولها حدود موثقة من Cloudflare. citeturn244774search0turn244774search1

### Bore
Bore هو نفق **TCP** وليس HTTP reverse proxy. عند التشغيل يستخدم منفذًا عامًا عشوائيًا على `BORE_SERVER`، والافتراضي هو `bore.pub`.

مثال:

`bore.pub:14070`

إذا تمكن الخادم من حل اسم `bore.pub` إلى IPv4، تعرض لوحة VPS أيضًا الشكل `PUBLIC ADDRESS = IP:PORT`.

لوحة VPS لا تعرض رابط HTTP لـBore، لأن Bore الرسمي ينقل TCP فقط. لذلك تعرض اللوحة HOST:PORT وtcp://HOST:PORT وIP:PORT إن أمكن. فتح tcp:// أو HOST:PORT في Chrome ليس اختبار HTTP صالحًا؛ استخدمه من عميل/تطبيق TCP، أو استخدم Cloudflare Quick Tunnel إذا كانت خدمتك HTTP/HTTPS. التوثيق الرسمي يوضح أن `bore local <PORT> --to bore.pub` يعطي عنوانًا عامًا بالشكل `bore.pub:<PORT>`. citeturn191981search1turn168848search0

## المنفذ
يمكن للوحة اكتشاف المنافذ التي يستمع عليها المشروع تلقائيًا، أو يمكن إدخال Port يدويًا من صفحة VPS.

## Supervisor
Cloudflare وBore منفصلان لكل مشروع. الـSupervisor يعيد تشغيل الـTunnel المطلوب إذا توقف، عند استمرار صلاحية المشروع وعدم إيقافه يدويًا.

## السجلات
سجلات المشروع وCloudflare وBore تحفظ محليًا ويطبق عليها نظام المسح الدوري الموجود في المشروع.

## Railway Networking
Railway يدعم HTTP/HTTPS عبر Public Networking، ويدعم TCP Proxy للخدمات التي تحتاج TCP مباشر. إذا كان الهدف خدمة HTTP عادية فـRailway/Cloudflare HTTP مناسب، بينما Bore مناسب لنقل TCP الخام. citeturn244774search5turn244774search6

## REX Security Hardening

The hosting panel now requires authenticated ownership checks for project APIs, blocks path traversal and unsafe archive extraction, disables in-process execution of user Flask code, strips host secrets from bot environments, and isolates each project under its own Unix account when the container runs as root.

For production, deploy with the included Dockerfile so `useradd` is available and `REQUIRE_BOT_ISOLATION=1` remains enabled. Do not set `ALLOW_UNSANDBOXED_BOTS=1` on a multi-tenant server.

The public project route no longer exposes a directory browser. User applications should run as separate processes; only safe static web assets are served by the panel route.


### التشغيل المحلي
- المنفذ المحلي الافتراضي للوحة: `8080`
- افتح: `http://127.0.0.1:8080`
- تم تجنب المنفذ `6000` لأنه محظور في متصفحات مثل Chrome كـ Unsafe Port.


### عزل المشاريع (REX)
- عند التشغيل بصلاحية root تستخدم الاستضافة UID/GID مستقل لكل مشروع عبر setuid/chown.
- عند عدم توفر root تستخدم `bubblewrap (bwrap)` إن كان مثبتًا لعزل نظام الملفات لكل مشروع.
- لا يتم السماح بالتشغيل غير المعزول افتراضيًا.
- على Linux/Termux بدون root: ثبّت `bubblewrap` وأعد تشغيل اللوحة.
- Console تبقى للعرض فقط؛ تنفيذ أوامر shell من داخل لوحة المستخدم معطّل حتى لا يتحول إلى تجاوز للعزل.


SECURITY NOTE
- Untrusted projects are not allowed to run without a real sandbox.
- Preferred isolation: root + per-project UID/GID, or bubblewrap (bwrap).
- TRUSTED_LOCAL_MODE=1 with LOCAL_SINGLE_USER_MODE=1 is an explicit developer override only for fully trusted local projects.
