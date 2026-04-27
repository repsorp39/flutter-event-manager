import 'package:event_manager/models/event.model.dart';
import 'package:event_manager/utils/event.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme(
          brightness: Brightness.light,
          primary: Color(0xFF000000),
          onPrimary: Color(0xFFffffff),
          secondary: Color(0xFF4b41e1),
          onSecondary: Color(0xFFffffff),
          error: Color(0xFFba1a1a),
          onError: Color(0xFFffffff),
          surface: Color(0xFFf7f9fb),
          onSurface: Color(0xFF191c1e),
          onBackground: Color(0xFF191c1e),
          errorContainer: Color(0xFFffdad6),
          secondaryFixedDim: Color(0xFFc3c0ff),
          surfaceDim: Color(0xFFd8dadc),
          onTertiaryContainer: Color(0xFF009668),
          inverseSurface: Color(0xFF2d3133),
          primaryContainer: Color(0xFF131b2e),
          tertiaryContainer: Color(0xFF002113),
          primaryFixedDim: Color(0xFFbec6e0),
          tertiaryFixed: Color(0xFF6ffbbe),
          onTertiaryFixed: Color(0XFF002113),
          surfaceContainerHigh: Color(0xFFe6e8ea),
          onSurfaceVariant: Color(0xFF45464d),
          surfaceContainerHighest: Color(0xFFe0e3e5),
          onPrimaryFixed: Color(0xFF131b2e),
          tertiary: Color(0xFF000000),
          onSecondaryContainer: Color(0xFFfffbff),
          onPrimaryFixedVariant: Color(0xFF3f465c),
          onSecondaryFixedVariant: Color(0xFF3323cc),
          surfaceContainerLowest: Color(0xFFffffff),
          surfaceBright: Color(0xFFf7f9fb),
          primaryFixed: Color(0xFFdae2fd),
          onErrorContainer: Color(0xFF93000a),
          outlineVariant: Color(0xFFc6c6cd),
          background: Color(0xFFf7f9fb),
          secondaryFixed: Color(0xFFe2dfff),
          surfaceVariant: Color(0xFFe0e3e5),
          onTertiary: Color(0xFFffffff),
          secondaryContainer: Color(0xFF645efb),
          surfaceTint: Color(0xFF565e74),
          onSecondaryFixed: Color(0xFF0f0069),
          onTertiaryFixedVariant: Color(0xFF005236),
          outline: Color(0xFF76777d),
          inversePrimary: Color(0xFFbec6e0),
          onPrimaryContainer: Color(0xFF7c839b),
          surfaceContainerLow: Color(0xFFf2f4f6),
          surfaceContainer: Color(0xFFeceef0),
          tertiaryFixedDim: Color(0xFF4edea3),
        ),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      // This call to setState tells the Flutter framework that something has
      // changed in this State, which causes it to rerun the build method below
      // so that the display can reflect the updated values. If we changed
      // _counter without calling setState(), then the build method would not be
      // called again, and so nothing would appear to happen.
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Evènements à venir"),
                              Text(
                                "Découvrez et participez aux sessions en temps réel organisées sur l'ensemble du réseau. Réservez votre place avant qu'il n'y en ait plus.",
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(onPressed: () {}, child: Text('Creer')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            StreamBuilder(
              stream: EventUtils.listEvents(),
              builder: (context, asyncSnapshot) {
                if (asyncSnapshot.hasError) return Text("Erreur de chargement");
                if (!asyncSnapshot.hasData)
                  return Center(child: CircularProgressIndicator());
                final events = asyncSnapshot.data!;
                return ListView.builder(
                  itemCount: events.length,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemBuilder: (contex, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 16.0,
                      ),
                      child: Eventcard(event: events[index]),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class Eventcard extends StatelessWidget {
  final EventModel event;
  Eventcard({required this.event});
  @override
  Widget build(BuildContext context) {
    final bool isLive = EventUtils.onLive(event);
    return Container(
      decoration: BoxDecoration(
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
        borderRadius: BorderRadius.circular(4),
        color: Colors.white,
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 100,
                height: 100,
                child: ClipRRect(
                  child: Image.network(event.imageUrl, fit: BoxFit.cover),
                ),
              ),
              if (isLive)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text("Live"),
                    ),
                  ),
                ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "${event.eventDate.day}/${event.eventDate.month}/${event.eventDate.year}",
                  ),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () {},
                        child: Text("Rejoindre"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
