import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Global navigator key for accessing context
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  runApp(SimpleI18nApp());
}

class SimpleI18nApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey, // Add navigator key
      title: 'Simple Remote i18n',
      theme: ThemeData(primarySwatch: Colors.blue),

      // i18n configuration
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        SimpleLocalizationsDelegate(),
      ],

      supportedLocales: [
        Locale('en'),
        Locale('es'),
        Locale('fr'),
      ],

      home: SimpleTextExample(),
    );
  }
}

// Simple Remote ARB Service with Assets Fallback
class SimpleArbService {
  // Mock remote ARB data - replace with your CDN URLs
  static final Map<String, Map<String, dynamic>> remoteArb = {
    'en': {
      "@@locale": "en",

      // Simple text strings
      "title": "Welcome to Our App",
      "@title": {"description": "Main title text"},

      "subtitle": "Experience the future today",
      "@subtitle": {"description": "Subtitle text"},

      // Paragraph content
      "welcomeParagraph":
          "Thank you for downloading our application. We are excited to have you as part of our community. This app will help you stay connected, productive, and informed throughout your day.",
      "@welcomeParagraph": {"description": "Welcome paragraph on home screen"},

      "featuresParagraph":
          "Our app includes many powerful features designed to enhance your experience. You can customize your dashboard, receive real-time notifications, sync across all your devices, and access premium content with your subscription.",
      "@featuresParagraph": {"description": "Features description paragraph"},

      "aboutParagraph":
          "Founded in 2024, our company is dedicated to creating innovative mobile solutions that make life easier. Our team of experienced developers and designers work tirelessly to bring you the best possible user experience.",
      "@aboutParagraph": {"description": "About company paragraph"},

      // Simple labels
      "getStartedButton": "Get Started",
      "learnMoreButton": "Learn More",
      "aboutButton": "About Us"
    },
    'es': {
      "@@locale": "es",
      "title": "Bienvenido a Nuestra App",
      "subtitle": "Experimenta el futuro hoy",
      "welcomeParagraph":
          "Gracias por descargar nuestra aplicación. Estamos emocionados de tenerte como parte de nuestra comunidad. Esta app te ayudará a mantenerte conectado, productivo e informado durante todo el día.",
      "featuresParagraph":
          "Nuestra app incluye muchas características poderosas diseñadas para mejorar tu experiencia. Puedes personalizar tu panel, recibir notificaciones en tiempo real, sincronizar en todos tus dispositivos y acceder a contenido premium con tu suscripción.",
      "aboutParagraph":
          "Fundada en 2024, nuestra empresa se dedica a crear soluciones móviles innovadoras que facilitan la vida. Nuestro equipo de desarrolladores y diseñadores experimentados trabaja incansablemente para brindarte la mejor experiencia de usuario posible.",
      "getStartedButton": "Comenzar",
      "learnMoreButton": "Saber Más",
      "aboutButton": "Sobre Nosotros"
    },
    'fr': {
      "@@locale": "fr",
      "title": "Bienvenue dans Notre App",
      "subtitle": "Découvrez l'avenir aujourd'hui",
      "welcomeParagraph":
          "Merci d'avoir téléchargé notre application. Nous sommes ravis de vous avoir dans notre communauté. Cette app vous aidera à rester connecté, productif et informé tout au long de votre journée.",
      "featuresParagraph":
          "Notre app comprend de nombreuses fonctionnalités puissantes conçues pour améliorer votre expérience. Vous pouvez personnaliser votre tableau de bord, recevoir des notifications en temps réel, synchroniser sur tous vos appareils et accéder au contenu premium avec votre abonnement.",
      "aboutParagraph":
          "Fondée en 2024, notre entreprise se consacre à créer des solutions mobiles innovantes qui facilitent la vie. Notre équipe de développeurs et designers expérimentés travaille sans relâche pour vous offrir la meilleure expérience utilisateur possible.",
      "getStartedButton": "Commencer",
      "learnMoreButton": "En Savoir Plus",
      "aboutButton": "À Propos"
    }
  };

  // Load from local assets folder as fallback
  static Future<Map<String, dynamic>?> loadFromAssets(
      String languageCode) async {
    try {
      // Load from assets/l10n/ folder
      final String content =
          await DefaultAssetBundle.of(navigatorKey.currentContext!)
              .loadString('assets/l10n/app_en.arb');
      print("-------------$content");
      return json.decode(content) as Map<String, dynamic>;
    } catch (e) {
      print('Error loading from assets: $e');
      return null;
    }
  }

  // Try remote first, then fallback to assets
  static Future<Map<String, dynamic>?> loadArbWithFallback(
      String languageCode) async {
    print('🌐 Attempting to load remote ARB for $languageCode...');

    // First, try loading from remote
    final remoteData = await loadRemoteArb(languageCode);
    if (remoteData != null) {
      print('✅ Successfully loaded remote ARB for $languageCode');
      return remoteData;
    }

    // If remote fails, fallback to local assets
    print(
        '⚠️  Remote loading failed, falling back to assets for $languageCode');
    final assetsData = await loadFromAssets(languageCode);
    if (assetsData != null) {
      print('✅ Successfully loaded ARB from assets for $languageCode');
      return assetsData;
    }

    print('❌ Both remote and assets loading failed for $languageCode');
    return null;
  }

  // Load ARB from remote source (with simulated failure option)
  static Future<Map<String, dynamic>?> loadRemoteArb(String languageCode,
      {bool simulateFailure = false}) async {
    try {
      // Simulate network delay
      await Future.delayed(Duration(milliseconds: 600));

      // Simulate network failure for testing (you can remove this)
      if (simulateFailure) {
        throw Exception('Simulated network failure');
      }

      // In real app, replace with actual HTTP call:
      /*
      final response = await http.get(
        Uri.parse('https://your-cdn.com/assets/l10n/app_$languageCode.arb'),
        timeout: Duration(seconds: 10),
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
      */

      // Return mock data (comment out to test fallback)
      return remoteArb[languageCode];
    } catch (e) {
      print('Remote ARB loading error: $e');
      return null;
    }
  }
}

// Simple Localizations Class
class SimpleLocalizations {
  final Locale locale;
  final Map<String, String> _translations = {};
  bool _isFromAssets = false; // Track source of translations

  SimpleLocalizations(this.locale);

  static SimpleLocalizations? of(BuildContext context) {
    return Localizations.of<SimpleLocalizations>(context, SimpleLocalizations);
  }

  // Load translations with fallback mechanism
  Future<bool> load({bool simulateRemoteFailure = false}) async {
    final arbData =
        await SimpleArbService.loadArbWithFallback(locale.languageCode);

    if (arbData != null) {
      arbData.forEach((key, value) {
        if (!key.startsWith('@') && !key.startsWith('@@')) {
          _translations[key] = value.toString();
        }
      });
      return true;
    }
    return false;
  }

  // Get translated string
  String text(String key) => _translations[key] ?? key;

  // Check if translations are from assets (fallback)
  bool get isFromAssets => _isFromAssets;

  // Convenient getters for our text content
  String get title => text('title');
  String get subtitle => text('subtitle');
  String get welcomeParagraph => text('welcomeParagraph');
  String get featuresParagraph => text('featuresParagraph');
  String get aboutParagraph => text('aboutParagraph');
  String get getStartedButton => text('getStartedButton');
  String get learnMoreButton => text('learnMoreButton');
  String get aboutButton => text('aboutButton');
}

// Simple Localizations Delegate
class SimpleLocalizationsDelegate
    extends LocalizationsDelegate<SimpleLocalizations> {
  @override
  bool isSupported(Locale locale) =>
      ['en', 'es', 'fr'].contains(locale.languageCode);

  @override
  Future<SimpleLocalizations> load(Locale locale) async {
    SimpleLocalizations localizations = SimpleLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(SimpleLocalizationsDelegate old) => false;
}

// Main Demo Widget
class SimpleTextExample extends StatefulWidget {
  @override
  _SimpleTextExampleState createState() => _SimpleTextExampleState();
}

class _SimpleTextExampleState extends State<SimpleTextExample> {
  String _currentPage = 'welcome';
  bool _simulateFailure = false; // Toggle for testing fallback
  String _loadingSource = ''; // Track what's being loaded

  @override
  Widget build(BuildContext context) {
    final localizations = SimpleLocalizations.of(context);
    final currentLocale = Localizations.localeOf(context);

    // Show loading while translations are being fetched
    if (localizations == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading translations...'),
              if (_loadingSource.isNotEmpty) ...[
                SizedBox(height: 8),
                Text(
                  _loadingSource,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.title),
        actions: [
          // Test fallback button
          IconButton(
            icon: Icon(_simulateFailure ? Icons.wifi_off : Icons.wifi),
            tooltip: _simulateFailure ? 'Enable Remote' : 'Test Fallback',
            onPressed: () {
              setState(() {
                _simulateFailure = !_simulateFailure;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_simulateFailure
                      ? 'Fallback mode enabled - will use assets'
                      : 'Remote mode enabled'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),

          // Simple language selector
          PopupMenuButton<String>(
            icon: Icon(Icons.language),
            onSelected: _changeLanguage,
            itemBuilder: (context) => [
              PopupMenuItem(value: 'en', child: Text('🇺🇸 English')),
              PopupMenuItem(value: 'es', child: Text('🇪🇸 Español')),
              PopupMenuItem(value: 'fr', child: Text('🇫🇷 Français')),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current language and source indicator
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.language, size: 16, color: Colors.blue[700]),
                      SizedBox(width: 8),
                      Text(
                        'Language: ${_getLanguageName(currentLocale.languageCode)}',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(_simulateFailure ? Icons.folder : Icons.cloud,
                          size: 16,
                          color: _simulateFailure
                              ? Colors.orange[700]
                              : Colors.green[700]),
                      SizedBox(width: 8),
                      Text(
                        'Source: ${_simulateFailure ? "Assets (Fallback)" : "Remote CDN"}',
                        style: TextStyle(
                            fontSize: 12,
                            color: _simulateFailure
                                ? Colors.orange[700]
                                : Colors.green[700]),
                      ),
                    ],
                  ),
                  if (_simulateFailure) ...[
                    SizedBox(height: 4),
                    Text(
                      '💡 Tap the WiFi icon to toggle between remote and fallback modes',
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ],
                ],
              ),
            ),

            SizedBox(height: 20),

            // Page content based on selection
            _buildPageContent(localizations),

            SizedBox(height: 30),

            // Navigation buttons
            //  _buildNavigationButtons(localizations),
          ],
        ),
      ),
    );
  }

  Widget _buildPageContent(SimpleLocalizations localizations) {
    switch (_currentPage) {
      case 'welcome':
        return _buildWelcomePage(localizations);
      case 'features':
        return _buildFeaturesPage(localizations);
      case 'about':
        return _buildAboutPage(localizations);
      default:
        return _buildWelcomePage(localizations);
    }
  }

  Widget _buildWelcomePage(SimpleLocalizations localizations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title text
        Text(
          localizations.title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.blue[700],
              ),
        ),

        SizedBox(height: 8),

        // Subtitle text
        Text(
          localizations.subtitle,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
        ),

        SizedBox(height: 24),

        // Welcome paragraph
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Text(
            localizations.welcomeParagraph,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  height: 1.6,
                  letterSpacing: 0.3,
                ),
            textAlign: TextAlign.justify,
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturesPage(SimpleLocalizations localizations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Features',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.green[700],
              ),
        ),
        SizedBox(height: 24),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.green[200]!),
          ),
          child: Text(
            localizations.featuresParagraph,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  height: 1.6,
                  letterSpacing: 0.3,
                ),
            textAlign: TextAlign.justify,
          ),
        ),
      ],
    );
  }

  Widget _buildAboutPage(SimpleLocalizations localizations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localizations.aboutButton,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.orange[700],
              ),
        ),
        SizedBox(height: 24),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.orange[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.orange[200]!),
          ),
          child: Text(
            localizations.aboutParagraph,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  height: 1.6,
                  letterSpacing: 0.3,
                ),
            textAlign: TextAlign.justify,
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationButtons(SimpleLocalizations localizations) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton(
          onPressed: () => setState(() => _currentPage = 'welcome'),
          style: ElevatedButton.styleFrom(
            backgroundColor: _currentPage == 'welcome' ? Colors.blue : null,
          ),
          child: Text(localizations.getStartedButton),
        ),
        ElevatedButton(
          onPressed: () => setState(() => _currentPage = 'features'),
          style: ElevatedButton.styleFrom(
            backgroundColor: _currentPage == 'features' ? Colors.green : null,
          ),
          child: Text(localizations.learnMoreButton),
        ),
        ElevatedButton(
          onPressed: () => setState(() => _currentPage = 'about'),
          style: ElevatedButton.styleFrom(
            backgroundColor: _currentPage == 'about' ? Colors.orange : null,
          ),
          child: Text(localizations.aboutButton),
        ),
      ],
    );
  }

  String _getLanguageName(String code) {
    const names = {'en': 'English', 'es': 'Español', 'fr': 'Français'};
    return names[code] ?? code;
  }

  void _changeLanguage(String languageCode) {
    // In a real app, you would use a state management solution
    // like Provider, Bloc, or Riverpod to change the app locale
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Language switching to $languageCode would be implemented with state management'),
        duration: Duration(seconds: 3),
      ),
    );
  }
}
