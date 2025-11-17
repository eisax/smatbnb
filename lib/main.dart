import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:smatbnb/app/register_cubits.dart';
import 'package:smatbnb/exports/main_export.dart';
import 'package:smatbnb/modules/chat/chat_audio/globals.dart';
import 'package:smatbnb/modules/chat_optimisation/registerar.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const apiKey = String.fromEnvironment('MCP_LLM_API_KEY', defaultValue: '');
  if (apiKey.isNotEmpty) {
    Gemini.init(apiKey: apiKey);
  }
  await initApp();
}

class EntryPoint extends StatefulWidget {
  const EntryPoint({
    super.key,
  });
  @override
  EntryPointState createState() => EntryPointState();
}

class EntryPointState extends State<EntryPoint> {
  @override
  void initState() {
    super.initState();
    ChatMessageHandler.handle();
    ChatGlobals.init();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        ...RegisterCubits().register(),
      ],
      child: Builder(
        builder: (BuildContext context) {
          return const App();
        },
      ),
    );
  }
}
