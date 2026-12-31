#!/bin/bash
set -e

echo "=========================================="
echo "  تجهيز مشروع الأهلة للآيفون (Capacitor)"
echo "=========================================="

npm install

if [ ! -d "ios" ]; then
  npx cap add ios
fi

if [ -f "resources/icon.png" ]; then
  npx @capacitor/assets generate --ios --iconBackgroundColor '#112b26' --splashBackgroundColor '#112b26' || true
fi

PLIST="ios/App/App/Info.plist"
if [ -f "$PLIST" ]; then
  /usr/libexec/PlistBuddy -c "Add :NSLocationWhenInUseUsageDescription string 'يُستخدم موقعك الجغرافي لحساب أوقات الصلاة واتجاه القبلة وإمكانية رؤية الهلال لمدينتك بدقة.'" "$PLIST" 2>/dev/null ||   /usr/libexec/PlistBuddy -c "Set :NSLocationWhenInUseUsageDescription 'يُستخدم موقعك الجغرافي لحساب أوقات الصلاة واتجاه القبلة وإمكانية رؤية الهلال لمدينتك بدقة.'" "$PLIST"

  /usr/libexec/PlistBuddy -c "Add :NSMotionUsageDescription string 'يُستخدم مستشعر الحركة والبوصلة لتحديد اتجاه القبلة بدقة.'" "$PLIST" 2>/dev/null ||   /usr/libexec/PlistBuddy -c "Set :NSMotionUsageDescription 'يُستخدم مستشعر الحركة والبوصلة لتحديد اتجاه القبلة بدقة.'" "$PLIST"
fi

if [ -f "adhan.mp3" ] || [ -f "adhan.m4a" ]; then
  SRC="adhan.mp3"
  [ -f "adhan.m4a" ] && SRC="adhan.m4a"
  echo "جاري تحويل $SRC إلى ios/App/App/adhan.caf (يجب أن تكون المدة أقل من ٢٩ ثانية)..."
  afconvert -f caff -d LEI16@44100 -c 1 "$SRC" "ios/App/App/adhan.caf" || true
fi

npx cap sync ios
echo "✅ تم التجهيز بنجاح! جاري فتح Xcode..."
npx cap open ios
