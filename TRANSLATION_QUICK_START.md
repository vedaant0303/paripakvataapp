# 🚀 Quick Start: Add Gemini Translation to Your App

## **Step-by-Step Implementation**

### **Step 1: Add Your API Key** ⚙️

1. Open `lib/services/ai_translation_service.dart`
2. Find line 7:
   ```dart
   static const String _apiKey = 'YOUR_GEMINI_API_KEY';
   ```
3. Replace with your actual Gemini API key from [Google AI Studio](https://makersuite.google.com/app/apikey)

---

### **Step 2: Import the Widget** 📦

Add this import to any screen you want to translate:

```dart
import '../widgets/translated_text.dart';
```

---

### **Step 3: Replace Text Widgets** 🔄

**Find this pattern:**
```dart
Text('Some text here')
```

**Replace with:**
```dart
TranslatedText('Some text here')
```

**That's it!** The text will automatically translate when the user changes language.

---

## **Example: Update Dashboard in 2 Minutes** ⚡

### **Current Code (main.dart, line ~800):**

```dart
// Welcome Card
Container(
  padding: const EdgeInsets.all(20),
  decoration: BoxDecoration(
    gradient: LinearGradient(
      colors: AppColors.tealGradient,
    ),
    borderRadius: BorderRadius.circular(20),
  ),
  child: Row(
    children: [
      // ... icon ...
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome Back!',  // ← UPDATE THIS
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'How are you feeling today?',  // ← UPDATE THIS
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    ],
  ),
)
```

### **Updated Code:**

```dart
// Welcome Card
Container(
  padding: const EdgeInsets.all(20),
  decoration: BoxDecoration(
    gradient: LinearGradient(
      colors: AppColors.tealGradient,
    ),
    borderRadius: BorderRadius.circular(20),
  ),
  child: Row(
    children: [
      // ... icon ...
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TranslatedText(  // ← CHANGED FROM Text
              'Welcome Back!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            TranslatedText(  // ← CHANGED FROM Text
              'How are you feeling today?',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    ],
  ),
)
```

**Just replace `Text` with `TranslatedText`!** 🎉

---

## **Example: Update Dashboard Cards** 📱

### **Current Code:**

```dart
DashboardCard(
  emoji: '📊',
  title: 'Scan Report',
  subtitle: 'Upload & analyze',
  gradientColors: AppColors.scannerColors,
  onTap: () { /* ... */ },
)
```

### **Option 1: Update DashboardCard Widget**

Open `lib/widgets/dashboard_card.dart` and replace `Text` with `TranslatedText` inside the widget.

### **Option 2: Pass TranslatedText as title**

If DashboardCard accepts a Widget for title:

```dart
DashboardCard(
  emoji: '📊',
  title: TranslatedText('Scan Report'),  // ← Pass TranslatedText
  subtitle: TranslatedText('Upload & analyze'),
  gradientColors: AppColors.scannerColors,
  onTap: () { /* ... */ },
)
```

---

## **Example: Update Login Screen** 🔐

### **Find in LoginScreen (main.dart ~line 265):**

```dart
const Text(
  'Paripakvata',
  style: TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.bold,
    color: Color(0xFFD4547C),
  ),
),
const SizedBox(height: 8),
const Text(
  'Your Pregnancy Companion',
  style: TextStyle(
    fontSize: 16,
    color: Color(0xFF666666),
  ),
),
```

### **Replace with:**

```dart
TranslatedText(
  'Paripakvata',
  style: TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.bold,
    color: AppColors.deepTeal,
  ),
),
const SizedBox(height: 8),
TranslatedText(
  'Your Pregnancy Companion',
  style: TextStyle(
    fontSize: 16,
    color: Color(0xFF666666),
  ),
),
```

---

## **Example: Update Button Text** 🔘

### **Current:**

```dart
ElevatedButton(
  onPressed: _handleLogin,
  child: Text(
    'Login',
    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  ),
)
```

### **Updated:**

```dart
ElevatedButton(
  onPressed: _handleLogin,
  child: TranslatedText(
    'Login',
    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  ),
)
```

---

## **Example: Update Form Labels** 📝

### **Current:**

```dart
TextFormField(
  controller: _emailController,
  decoration: InputDecoration(
    labelText: 'Email',
    hintText: 'Enter your email',
    prefixIcon: Icon(Icons.email),
  ),
)
```

### **Updated:**

For form fields, you need to get the translated text first:

```dart
// At the top of your State class:
String _emailLabel = 'Email';
String _emailHint = 'Enter your email';

// In initState or when language changes:
@override
void didChangeDependencies() {
  super.didChangeDependencies();
  _updateTranslations();
}

Future<void> _updateTranslations() async {
  final lang = Provider.of<LanguageProvider>(context, listen: false);
  final translations = await Translator.translateBatch(
    ['Email', 'Enter your email'],
    lang.locale.languageCode,
  );
  setState(() {
    _emailLabel = translations['Email'] ?? 'Email';
    _emailHint = translations['Enter your email'] ?? 'Enter your email';
  });
}

// Then use the variables:
TextFormField(
  controller: _emailController,
  decoration: InputDecoration(
    labelText: _emailLabel,
    hintText: _emailHint,
    prefixIcon: Icon(Icons.email),
  ),
)
```

**Or simpler - wrap the entire form:**

```dart
// Just use TranslatedText for labels outside the field:
Column(
  children: [
    TranslatedText('Email', style: TextStyle(fontWeight: FontWeight.bold)),
    SizedBox(height: 8),
    TextFormField(
      controller: _emailController,
      decoration: InputDecoration(
        hintText: 'Enter your email',  // Use simple English, translate manually
        prefixIcon: Icon(Icons.email),
      ),
    ),
  ],
)
```

---

## **Testing Your Implementation** 🧪

### **1. Run the App:**

```powershell
flutter run
```

### **2. Change Language:**

- Click the language dropdown in the top-right
- Select "हिंदी (Hindi)" or any other language
- Watch the text automatically translate!

### **3. Check Console:**

You should see logs like:
```
Translation cached: Welcome Back! -> स्वागत है!
Translation cached: How are you feeling today? -> आज आप कैसा महसूस कर रहे हैं?
```

### **4. Test Caching:**

- Change to Hindi → Translations load (may take 1-2 seconds first time)
- Change back to English → Instant
- Change to Hindi again → Instant (from cache!)

---

## **Common Patterns** 🎯

### **Pattern 1: Simple Text**

```dart
// Before
Text('Hello World')

// After
TranslatedText('Hello World')
```

### **Pattern 2: Styled Text**

```dart
// Before
Text(
  'Hello World',
  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
)

// After
TranslatedText(
  'Hello World',
  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
)
```

### **Pattern 3: Text with Max Lines**

```dart
// Before
Text(
  'Long text here...',
  maxLines: 2,
  overflow: TextOverflow.ellipsis,
)

// After
TranslatedText(
  'Long text here...',
  maxLines: 2,
  overflow: TextOverflow.ellipsis,
)
```

### **Pattern 4: Centered Text**

```dart
// Before
Text(
  'Centered',
  textAlign: TextAlign.center,
)

// After
TranslatedText(
  'Centered',
  textAlign: TextAlign.center,
)
```

---

## **Priority List for Updates** 📋

Update screens in this order for best user experience:

### **High Priority (Do First):**

1. ✅ **Login Screen** - First thing users see
2. ✅ **Dashboard** - Main navigation hub
3. ✅ **Custom App Bar** - Always visible
4. ✅ **Welcome Messages** - User-facing text

### **Medium Priority (Do Next):**

5. ⏳ **Doctor List Screen** - Important feature
6. ⏳ **Book Consultation** - User interaction
7. ⏳ **Mental Health Dashboard** - Key content
8. ⏳ **Diet Planner** - Daily use

### **Low Priority (Do Later):**

9. ⏳ **Settings Screens** - Less frequent
10. ⏳ **Profile Pages** - Secondary
11. ⏳ **Error Messages** - Edge cases
12. ⏳ **Tooltips & Hints** - Minor text

---

## **Performance Tips** ⚡

### **1. Preload on App Start**

Add to `main()`:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await Supabase.initialize(...);
  
  // Preload translations
  final translationService = AiTranslationService();
  await translationService.preloadCommonStrings('hi');
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: const MyApp(),
    ),
  );
}
```

### **2. Batch Translate Screens**

When opening a new screen with lots of text:

```dart
@override
void initState() {
  super.initState();
  _loadTranslations();
}

Future<void> _loadTranslations() async {
  final lang = Provider.of<LanguageProvider>(context, listen: false);
  
  // Translate all screen text at once
  final texts = [
    'Welcome',
    'Profile',
    'Settings',
    'Logout',
    // ... all your screen text
  ];
  
  await Translator.translateBatch(texts, lang.locale.languageCode);
  // Now all these are cached and will load instantly!
}
```

---

## **Troubleshooting** 🔧

### **Issue: "API Key not valid"**

**Solution:**
1. Get new key from [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Replace in `lib/services/ai_translation_service.dart`
3. Make sure no extra spaces

### **Issue: Text not translating**

**Solution:**
1. Check import: `import '../widgets/translated_text.dart';`
2. Make sure using `TranslatedText()` not `Text()`
3. Check console for errors
4. Verify internet connection

### **Issue: Slow performance**

**Solution:**
1. Use batch translation
2. Preload common strings
3. First load is slow, but cached loads are instant
4. Consider updating fewer screens initially

---

## **Complete Example Screen** 📱

Here's a complete example of a translated screen:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../widgets/translated_text.dart';
import '../utils/app_colors.dart';

class ExampleScreen extends StatelessWidget {
  const ExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TranslatedText('Example Screen'),
        backgroundColor: AppColors.deepTeal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TranslatedText(
              'Welcome to the app!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.deepTeal,
              ),
            ),
            SizedBox(height: 16),
            TranslatedText(
              'This text will automatically translate to the selected language.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Your action
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepTeal,
              ),
              child: TranslatedText(
                'Click Me',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## **Summary** 📝

1. **Add API key** to `ai_translation_service.dart`
2. **Import** `translated_text.dart` in your screens
3. **Replace** `Text()` with `TranslatedText()`
4. **Test** by changing language
5. **Enjoy** automatic translations! 🎉

**That's it! Your app is now multilingual! 🌍**

---

**Questions? Check the full guide in `GEMINI_TRANSLATION_SETUP.md`**
