# శ్రీనివాసరావు సేవా వేదిక — Backend-ready Flutter build

## ఈ వెర్షన్‌లో
- Supabase SMS OTP Login / Verification (provider setup అవసరం)
- సభ్యుల పేరు, గ్రామం ప్రొఫైల్ నమోదు
- ప్రొఫైల్ పేజీ మరియు Sign out
- సహాయ అభ్యర్థనలు Supabase databaseలో సేవ్
- Admin Panel: అభ్యర్థనలను పరిశీలనలో / పరిష్కరించబడింది అని మార్చడం
- Android, iOS కోసం Flutter source

## మొదటి సారి సెటప్
1. Supabaseలో కొత్త project సృష్టించండి.
2. Authentication → Providers → Phone enable చేయండి.
3. SMS provider (Supabase support చేసే provider) configure చేయండి. SMS provider లేకుండా నిజమైన OTP రాదు.
4. SQL Editorలో `supabase/schema.sql` మొత్తం run చేయండి.
5. ఈ ప్యాకేజీలో మీరు ఇచ్చిన Project URL మరియు Publishable Key డిఫాల్ట్‌గా జోడించబడ్డాయి. అవసరమైతే build సమయంలో `--dart-define` ద్వారా వేరే విలువలు ఇవ్వవచ్చు.
6. కంప్యూటర్‌లో Flutter ఏర్పాటు చేసిన తర్వాత project folderలో `flutter pub get` ఆపై `flutter run` నడపండి.

## Admin role
మొదట మీ మొబైల్‌తో OTP login చేసి profile create చేయండి. ఆ తర్వాత Supabase SQL Editorలో:
`update public.profiles set role = 'admin' where phone = '+91మీ10అంకెలనంబర్';`
ఇది చేసిన తర్వాత appలో Profile tabలో Admin Panel కనిపిస్తుంది.

## ముఖ్యమైన భద్రత
- Service-role keyని appలో ఎప్పుడూ పెట్టకండి. Anon/publishable key మాత్రమే.
- Admin roleను client నుంచి మార్చే policy లేదు; SQL Editorలో నమ్మకమైన నిర్వాహకుడికే ఇవ్వండి.
- Productionకి ముందు privacy policy, consent, data retention, abuse reporting, backup, SMS charges, App Store / Play Store signing setup అవసరం.
- OTP/SMS charges provider మరియు country మీద ఆధారపడి ఉంటాయి.
- ఈ ZIP Flutter source code మాత్రమే; APK/IPA ఇన్‌స్టాల్ ఫైల్ కాదు. SMS provider/test phone OTP, Android/iOS build, నిజమైన పరికరాల పరీక్ష, privacy policy, store signing ஆகியவை releaseకి ముందు செய்யப்பட வேண்டும். Source code build-ஐ இந்த சூழலில் compile செய்து சரிபார்க்கவில்லை.
