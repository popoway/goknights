import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_i18n/flutter_i18n.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:flutter_chat_core/flutter_chat_core.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:material_ui/material_ui.dart' as material_ui;
import 'package:http/http.dart' as http;

// For the testing purposes, you should probably use https://pub.dev/packages/uuid.
String randomString() {
  final random = Random.secure();
  final values = List<int>.generate(16, (i) => random.nextInt(255));
  return base64UrlEncode(values);
}

// Matches the first http(s) URL found within a block of text.
final RegExp _urlPattern = RegExp(r'https?://[^\s]+');

// Define OpenAI API JSON request
// sample request:
// {"messages":[{"role": "system", "content": "You are a helpful assistant."},{"role": "user", "content": "Does Azure OpenAI support customer managed keys?"},{"role": "assistant", "content": "Yes, customer managed keys are supported by Azure OpenAI."},{"role": "user", "content": "Do other Azure AI services support this too?"}]}
class OpenAIRequest {
  final List<Map<String, String>> messages;

  OpenAIRequest(this.messages);

  // https://help.openai.com/en/articles/5247780-using-logit-bias-to-define-token-probability
  // https://platform.openai.com/tokenizer?view=bpe
  Map<String, dynamic> toJson() => {
        'temperature': 0.2,
        'logit_bias': {
          // prevent ChatKnights from saying certain things
          '25688': -100, // .aspx
          '300': -100, // as
          '1804': -100, // px
          '2628': -100, // .html
          '30089': -100, // /default
          '58290': -100, // .asp
          '13671': -100, // asp
          '16744': -100, // /P
        },
        'messages': messages,
      };
}

class MyChatPage extends StatefulWidget {
  const MyChatPage({super.key});

  @override
  State<MyChatPage> createState() => _MyChatPageState();
}

class _MyChatPageState extends State<MyChatPage> {
  @override
  void initState() {
    super.initState();
    nextTryExample();
  }

  @override
  void dispose() {
    _tryExampleTimer?.cancel();
    _chatController.dispose();
    super.dispose();
  }

  List<String> tryExamples = [];
  String tryExample = 'How do I join a club?';

  final _chatController = InMemoryChatController();
  Timer? _tryExampleTimer;
  final _user = const User(id: '82091008-a484-4a89-ae75-a22bf8d6f3ac');
  final _bot = const User(
      id: 'f3f0a4e1-9c0a-4f1a-8a4f-5e4d4c7b0f3a',
      name: 'ChatKnights AI',
      imageSource:
          "https://github.com/popoway/goknights/blob/main/assets/icon/icon-scaled-128px.png?raw=true");
  final _endpoint = dotenv.env['OPENAI_API_ENDPOINT'];
  final _key = dotenv.env['OPENAI_API_KEY'];
  final _model = dotenv.env['OPENAI_API_MODEL'];

  Future<User?> _resolveUser(UserID id) async {
    if (id == _user.id) return _user;
    if (id == _bot.id) return _bot;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    var brightness = MediaQuery.of(context).platformBrightness;
    bool isDarkMode = brightness == Brightness.dark;

    tryExamples = [
      FlutterI18n.translate(context, "chat.try-example-1"),
      FlutterI18n.translate(context, "chat.try-example-2"),
      FlutterI18n.translate(context, "chat.try-example-3"),
      FlutterI18n.translate(context, "chat.try-example-4"),
      FlutterI18n.translate(context, "chat.try-example-5")
    ];

    final baseTheme = isDarkMode ? ChatTheme.dark() : ChatTheme.light();
    final theme = baseTheme.copyWith(
      colors: baseTheme.colors.copyWith(primary: const Color(0xFFE71939)),
    );

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.colors.surface,
        // stand-in for the removed avatar-tap gesture that used to clear the chat
        actions: [
          IconButton(
            icon: const Icon(CupertinoIcons.pencil_slash),
            color: isDarkMode ? CupertinoColors.white : Colors.black,
            onPressed: () => _showAlertDialog(context),
          ),
        ],
      ),
      body: material_ui.Material(
        color: theme.colors.surface,
        child: Chat(
          currentUserId: _user.id,
          resolveUser: _resolveUser,
          chatController: _chatController,
          onMessageSend: _handleSendPressed,
          onMessageTap: _handleMessageTapped,
          onMessageLongPress: _handleMessageLongPressed,
          theme: theme,
          builders: Builders(
            composerBuilder: (context) => Composer(
              hintText: FlutterI18n.translate(context, "chat.placeholder"),
              sendIcon: Icon(
                CupertinoIcons.arrow_up_circle_fill,
                color: const Color(0xFFE71939),
              ),
            ),
            emptyChatListBuilder: (context) => Material(
              color: theme.colors.surface,
              child: _buildEmptyState(context, isDarkMode),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDarkMode) {
    return LayoutBuilder(
      builder: (context, constraints) => GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 32),
                      const CircleAvatar(
                        radius: 36,
                        backgroundImage:
                            AssetImage('assets/icon/icon-scaled.png'),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        FlutterI18n.translate(context, "chat.title"),
                        style: TextStyle(
                          color:
                              isDarkMode ? CupertinoColors.white : Colors.black,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        FlutterI18n.translate(context, "chat.subtitle"),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color:
                              isDarkMode ? CupertinoColors.white : Colors.black,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${FlutterI18n.translate(context, "chat.try-it")}:',
                            style: TextStyle(
                              color: isDarkMode
                                  ? CupertinoColors.white
                                  : Colors.black,
                              fontSize: 16,
                            ),
                          ),
                          TextButton(
                            onPressed: () => _handleSendPressed(tryExample),
                            child: Text(
                              tryExample,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFE71939),
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            FlutterI18n.translate(context, "chat.disclaimer"),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: CupertinoColors.inactiveGray,
                              fontSize: 13,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              _launchURL(
                                  'https://github.com/popoway/goknights/wiki/Introducing-ChatKnights');
                            },
                            child: Text(
                              FlutterI18n.translate(
                                  context, "button.learn-more"),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFE71939),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<http.Response> fetchCompletion(String partialRequest) async {
    print(partialRequest);
    try {
      return await http.post(
          Uri.parse(
              "https://$_endpoint/openai/deployments/$_model/chat/completions?api-version=2024-07-01-preview"),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
            'api-key': _key!,
          },
          body: partialRequest);
    } catch (e) {
      print('Exception caught: $e');
      // Handle the exception here
    }
    return Future.value(http.Response('{"error": "Exception caught"}', 500));
  }

  /// Composes request JSON for Azure OpenAI API
  ///
  /// https://learn.microsoft.com/en-us/azure/ai-services/openai/reference
  ///
  /// messages: list of previous messages, including user's and ChatKnights'
  ///
  /// userMessage: user's newest message to ChatKnights
  Future<String> _composeRequestJSON(
      List<TextMessage> messages, String userMessage) async {
    OpenAIRequest msg = OpenAIRequest([]);
    // get content from assets/knowledgebase/system-message.txt
    Future<String> systemMessage = DefaultAssetBundle.of(context)
        .loadString('assets/knowledgebase/system-message.txt');
    systemMessage.then((value) {
      msg.messages.add({"role": "system", "content": value});
      // messages are stored oldest-first; append them in that order
      for (final message in messages) {
        msg.messages.add({
          "role": message.authorId == _user.id ? "user" : "assistant",
          "content": message.text
        });
      }
    });
    await systemMessage;
    return jsonEncode(msg);
  }

  void _handleSendPressed(String text) {
    // if message == "demo", show a demo message
    if (text == "demo") {
      var textMessage = Message.text(
        id: randomString(),
        authorId: _user.id,
        createdAt: DateTime.now(),
        text: "Where is the tutoring center?",
        status: MessageStatus.sent,
      );
      var textMessage2 = Message.text(
        id: randomString(),
        authorId: _bot.id,
        createdAt: DateTime.now(),
        text:
            "The QC Learning Commons, which includes the Academic Support Center on campus, is located in Kiely Hall 131. You can find more information about their services at https://www.qc.cuny.edu/academics/qclc/.",
      );
      var textMessage3 = Message.text(
        id: randomString(),
        authorId: _user.id,
        createdAt: DateTime.now(),
        text: "I need to swap a class.",
        status: MessageStatus.sent,
      );
      var textMessage4 = Message.text(
        id: randomString(),
        authorId: _bot.id,
        createdAt: DateTime.now(),
        text:
            "You can swap a class using the CUNYfirst Schedule Builder at https://sb.cunyfirst.cuny.edu/. If you need help with CUNYfirst, you can contact the ITS Tech Helpdesk at I Building 200 or visit their website at https://support.qc.cuny.edu/.",
      );
      _chatController.insertMessage(textMessage);
      _chatController.insertMessage(textMessage2);
      _chatController.insertMessage(textMessage3);
      _chatController.insertMessage(textMessage4);
      return;
    }
    // if the message is too short, tell the user to type more
    else if (text.length < 7) {
      var textMessage = Message.text(
        id: randomString(),
        authorId: _user.id,
        createdAt: DateTime.now(),
        text: text,
      );
      var textMessage2 = Message.text(
        id: randomString(),
        authorId: _bot.id,
        createdAt: DateTime.now(),
        text: FlutterI18n.translate(context, "chat.too-short"),
      );
      _chatController.insertMessage(textMessage);
      _chatController.insertMessage(textMessage2);
      return;
    }

    var textMessage = Message.text(
      id: randomString(),
      authorId: _user.id,
      createdAt: DateTime.now(),
      text: text,
      status: MessageStatus.sending,
    );

    _chatController.insertMessage(textMessage);

    Future.delayed(const Duration(milliseconds: 500), () async {
      var sentMessage = textMessage.copyWith(status: MessageStatus.sent);
      _chatController.updateMessage(textMessage, sentMessage);

      // send message to Azure OpenAI API
      http.Response response;
      String responseContent = "Error: No response.";
      try {
        final previousMessages =
            _chatController.messages.whereType<TextMessage>().toList();
        response = await fetchCompletion(
            await _composeRequestJSON(previousMessages, text));
        print(utf8.decode(response.bodyBytes));
        var responseJSON = jsonDecode(utf8.decode(response.bodyBytes));
        // sample response:
        // {"id":"chatcmpl-8f6aKXU20mj0koJvwLXLe9eb9Qynw","object":"chat.completion","created":1704807452,"model":"gpt-35-turbo","choices":[{"finish_reason":"stop","index":0,"message":{"role":"assistant","content":"Yes, many Azure AI services support customer managed keys. These include Azure Cognitive Services, Azure Machine Learning, and Azure Databricks."}}],"usage":{"prompt_tokens":59,"completion_tokens":27,"total_tokens":86}}
        responseContent = responseJSON['choices'][0]['message']['content'];
      } catch (e) {
        print('Exception caught: $e');
        responseContent = FlutterI18n.translate(context, "chat.error");
        // Handle the exception here
      }
      var responseMessage = Message.text(
        id: randomString(),
        authorId: _bot.id,
        createdAt: DateTime.now(),
        text: responseContent,
      );

      _chatController.insertMessage(responseMessage);
    });
  }

  void _handleMessageTapped(
    BuildContext context,
    Message message, {
    required int index,
    required TapUpDetails details,
  }) {
    if (message is! TextMessage) return;
    final url = _urlPattern.firstMatch(message.text)?.group(0);
    if (url != null) {
      _launchURL(url);
    }
  }

  void _showAlertDialog(BuildContext context) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) => CupertinoAlertDialog(
        title: const Text('Alert'),
        content: const Text('Remove all messages?'),
        actions: <CupertinoDialogAction>[
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('No'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              // remove all messages
              _chatController.setMessages([]);
              Navigator.pop(context);
            },
            child: const Text('Yes'),
          ),
        ],
        insetAnimationDuration: const Duration(milliseconds: 50),
      ),
    );
  }

  void _handleMessageLongPressed(
    BuildContext context,
    Message msg, {
    required int index,
    required LongPressStartDetails details,
  }) async {
    if (msg is! TextMessage) return;
    Clipboard.setData(ClipboardData(text: msg.text));
    // add a new message to the chat
    var textMessage2 = Message.text(
      id: randomString(),
      authorId: _bot.id,
      createdAt: DateTime.now(),
      text: 'Message copied!',
    );
    _chatController.insertMessage(textMessage2);
    // remove the message
    Future.delayed(const Duration(milliseconds: 1000), () async {
      _chatController.removeMessage(textMessage2);
    });
  }

  void nextTryExample() {
    _tryExampleTimer?.cancel();
    _tryExampleTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      // randomly select a new try example
      var rng = Random();
      var newTryExample = tryExample;
      do {
        newTryExample = tryExamples[rng.nextInt(tryExamples.length)];
      } while (newTryExample == tryExample);
      setState(() {
        tryExample = newTryExample;
      });
    });
  }
}

Future<void> _launchURL(String url) async {
  final Uri uri = Uri.parse(url);
  if (!await launchUrl(uri)) {
    throw Exception('Could not launch $url');
  }
}
