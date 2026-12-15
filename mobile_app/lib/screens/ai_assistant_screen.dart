import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/prototype_notice_banner.dart';
import '../widgets/punjab_app_bar.dart';
import '../widgets/punjab_bottom_nav.dart';

/// Screen 17 of 22: AI Civic Assistant (Urdu & English placeholder; excludes women's safety).
class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _inputController = TextEditingController();
  final List<Map<String, String>> _messages = [
    {
      'sender': 'assistant',
      'text': 'Assalam-o-Alaikum! Ask me how to submit a complaint or check your general complaint status (Urdu / English).',
    },
  ];
  bool _sending = false;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage([String? preset]) async {
    final text = (preset ?? _inputController.text).trim();
    if (text.isEmpty) return;
    _inputController.clear();
    final appState = AppStateScope.of(context);
    setState(() {
      _messages.add({'sender': 'citizen', 'text': text});
      _sending = true;
    });

    final reply = await appState.complaintService.askAiAssistant(
      message: text,
      language: appState.language,
    );
    if (!mounted) return;
    setState(() {
      _messages.add({'sender': 'assistant', 'text': reply});
      _sending = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      appBar: const PunjabAppBar(title: 'AI Civic Assistant'),
      bottomNavigationBar: const PunjabBottomNav(currentIndex: 2),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                children: [
                  const PrototypeNoticeBanner(
                    text: 'AI Placeholder: Shows only your own non-private complaints. Women safety reports are never disclosed here.',
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Wrap(
                        spacing: 8,
                        children: [
                          ActionChip(
                            label: const Text('Check my status'),
                            onPressed: () => _sendMessage('Check my complaint status'),
                          ),
                          ActionChip(
                            label: const Text('How to report?'),
                            onPressed: () => _sendMessage('How can I submit a complaint?'),
                          ),
                        ],
                      ),
                      ChoiceChip(
                        label: Text(appState.language == 'ur' ? 'اردو' : 'EN'),
                        selected: true,
                        onSelected: (_) => appState.setLanguage(appState.language == 'en' ? 'ur' : 'en'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _messages.length,
                itemBuilder: (context, idx) {
                  final msg = _messages[idx];
                  final isUser = msg['sender'] == 'citizen';
                  return Align(
                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      constraints: const BoxConstraints(maxWidth: 290),
                      decoration: BoxDecoration(
                        color: isUser ? AppTheme.punjabGreen : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: isUser ? null : Border.all(color: AppTheme.cardBorder),
                      ),
                      child: Text(
                        msg['text'] ?? '',
                        style: TextStyle(color: isUser ? Colors.white : AppTheme.ink, fontSize: 13.5),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      decoration: const InputDecoration(hintText: 'Ask in English or Urdu...'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: AppTheme.punjabGreen),
                    onPressed: _sending ? null : () => _sendMessage(),
                    icon: const Icon(Icons.send, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
