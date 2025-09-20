import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

/// Delad app-state mellan sidorna
class AppState extends ChangeNotifier {
  String name = '';
  bool enableNotifications = false;
  double volume = 50;

  void setName(String v) {
    name = v;
    notifyListeners();
  }

  void setNotifications(bool v) {
    enableNotifications = v;
    notifyListeners();
  }

  void setVolume(double v) {
    volume = v;
    notifyListeners();
  }
}

class AppStateProvider extends InheritedNotifier<AppState> {
  const AppStateProvider({
    super.key,
    required AppState notifier,
    required this.child,
  }) : super(notifier: notifier, child: child);

  final Widget child;

  static AppState of(BuildContext context) {
    final widget =
    context.dependOnInheritedWidgetOfExactType<AppStateProvider>();
    assert(widget != null, 'AppStateProvider saknas i trädet');
    return widget!.notifier!;
  }

  @override
  bool updateShouldNotify(covariant InheritedNotifier<AppState> oldWidget) => true;
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppState();
    return AppStateProvider(
      notifier: appState,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Crossplattform app',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const HomePage(),
          '/details': (context) => const DetailsPage(),
        },
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

/// Sida 1:
/// - TextFormField, Switch, Slider (3 interaktiva widgets)
/// - ElevatedButton (navigerar)
/// - Image.asset (lokal), Image.network (URI)
class _HomePageState extends State<HomePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateProvider.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Start')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Lokal resurs
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/app_banner.png',
                  height: 160,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 16),
              // URI från webben
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  'https://picsum.photos/800/200',
                  height: 120,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 24),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // (1) TextFormField
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Ditt namn',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Ange ett namn' : null,
                    ),
                    const SizedBox(height: 16),

                    // (2) Switch
                    SwitchListTile(
                      title: const Text('Aktivera notiser'),
                      value: app.enableNotifications,
                      onChanged: (v) => app.setNotifications(v),
                    ),
                    const SizedBox(height: 8),

                    // (3) Slider
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Volym: ${app.volume.toStringAsFixed(0)}'),
                        Slider(
                          value: app.volume,
                          min: 0,
                          max: 100,
                          divisions: 10,
                          label: app.volume.toStringAsFixed(0),
                          onChanged: (v) => setState(() => app.setVolume(v)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Navigering
                    ElevatedButton.icon(
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Gå till detaljer'),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          AppStateProvider.of(context)
                              .setName(_nameController.text.trim());
                          Navigator.pushNamed(context, '/details');
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DetailsPage extends StatelessWidget {
  const DetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateProvider.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detaljer'),
        leading: IconButton(
          tooltip: 'Tillbaka',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: DefaultTextStyle.merge(
                style: const TextStyle(fontSize: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person, size: 48),
                    const SizedBox(height: 12),
                    Text('Hej, ${app.name.isEmpty ? 'vän' : app.name}!'),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.notifications),
                        const SizedBox(width: 8),
                        Text(app.enableNotifications ? 'Notiser: På' : 'Notiser: Av'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.volume_up),
                        const SizedBox(width: 8),
                        Text('Volym: ${app.volume.toStringAsFixed(0)}'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      icon: const Icon(Icons.home),
                      label: const Text('Tillbaka till start'),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}