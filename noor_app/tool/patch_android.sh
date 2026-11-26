#!/usr/bin/env bash
set -euo pipefail
M=android/app/src/main/AndroidManifest.xml

# نام اپ
sed -i 's/android:label="[^"]*"/android:label="نور گناوه"/' "$M"

# دسترسی اینترنت (در نسخه release پیش‌فرض نیست)
if ! grep -q 'android.permission.INTERNET' "$M"; then
  sed -i 's#<application#<uses-permission android:name="android.permission.INTERNET"/>\n    <application#' "$M"
fi

# اجازه باز کردن لینک‌ها (واتساپ، بله، مرورگر) در اندروید ۱۱ به بالا
if ! grep -q '<data android:scheme="https"' "$M"; then
  python3 - "$M" <<'EOF'
import sys,re
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
intent='''        <intent>
            <action android:name="android.intent.action.VIEW" />
            <data android:scheme="https" />
        </intent>
'''
if '<queries>' in s:
    s=s.replace('<queries>','<queries>\n'+intent,1)
else:
    s=s.replace('</manifest>','    <queries>\n'+intent+'    </queries>\n</manifest>')
open(p,'w',encoding='utf-8').write(s)
EOF
fi

cat "$M"
