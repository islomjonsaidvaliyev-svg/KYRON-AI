import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../core/theme/kyron_colors.dart';
import '../tools/offline_tools_screen.dart';

class VoiceStudioScreen extends StatefulWidget {
  const VoiceStudioScreen({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  State<VoiceStudioScreen> createState() => _VoiceStudioScreenState();
}

class _VoiceStudioScreenState extends State<VoiceStudioScreen> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _text = TextEditingController();
  List<stt.LocaleName> _speechLocales = <stt.LocaleName>[];
  List<String> _ttsLanguages = <String>[];
  String? _selectedLocale;
  String? _selectedTtsLanguage;
  bool _speechReady = false;
  bool _listening = false;
  bool _offlineOnly = true;
  bool _loading = true;
  String _status = 'Ovoz tizimi tekshirilmoqda…';
  double _rate = .48;
  double _pitch = 1;
  double _volume = 1;
  List<Map<String, dynamic>> _ttsVoices = <Map<String, dynamic>>[];
  int? _selectedVoiceIndex;

  @override
  void initState() {
    super.initState();
    _initializeVoice();
  }

  Future<void> _initializeVoice() async {
    try {
      final ready = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;
          setState(() {
            _listening = status == 'listening';
            if (status == 'done' || status == 'notListening') {
              _status = 'Tinglash tugadi';
            }
          });
        },
        onError: (error) {
          if (!mounted) return;
          setState(() {
            _listening = false;
            _status = 'Nutqni aniqlash xatosi: ${error.errorMsg}';
          });
        },
      );
      final locales = ready ? await _speech.locales() : <stt.LocaleName>[];
      final languages = await _tts.getLanguages;
      final voices = await _tts.getVoices;
      if (!mounted) return;
      final ttsLanguages = (languages as List<dynamic>)
          .whereType<String>()
          .toList(growable: false);
      final ttsVoices = (voices as List<dynamic>)
          .whereType<Map>()
          .map((voice) => Map<String, dynamic>.from(voice))
          .where((voice) => voice['networkConnectionRequired'] != true)
          .toList(growable: false);
      setState(() {
        _speechReady = ready;
        _speechLocales = locales;
        _ttsLanguages = ttsLanguages;
        _ttsVoices = ttsVoices;
        _selectedVoiceIndex = ttsVoices.isEmpty ? null : 0;
        _selectedTtsLanguage = ttsLanguages.contains('uz-UZ')
            ? 'uz-UZ'
            : (ttsLanguages.isNotEmpty ? ttsLanguages.first : null);
        _selectedLocale = locales.any((locale) => locale.localeId == 'uz-UZ')
            ? 'uz-UZ'
            : locales.any((locale) => locale.localeId == 'en-US')
                ? 'en-US'
                : (locales.isNotEmpty ? locales.first.localeId : null);
        _loading = false;
        _status = ready
            ? 'Qurilma nutq xizmatiga tayyor'
            : 'Qurilmada nutq xizmati topilmadi';
      });
      await _tts.setSpeechRate(_rate);
      await _tts.setPitch(_pitch);
      await _tts.setVolume(_volume);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _status = 'Ovoz xizmatini ishga tushirib bo‘lmadi';
      });
    }
  }

  Future<void> _startListening() async {
    if (!_speechReady || _selectedLocale == null || _listening) return;
    setState(() => _status = _offlineOnly
        ? 'Offline nutq aniqlash sinab ko‘rilmoqda…'
        : 'Nutq tinglanmoqda…');
    try {
      await _speech.listen(
        onResult: (result) {
          if (!mounted) return;
          setState(() => _text.text = result.recognizedWords);
          if (result.finalResult) _runLocalCommand(result.recognizedWords);
        },
        listenOptions: stt.SpeechListenOptions(
          localeId: _selectedLocale,
          onDevice: _offlineOnly,
          partialResults: true,
          cancelOnError: true,
          listenFor: const Duration(seconds: 35),
          pauseFor: const Duration(seconds: 4),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _listening = false;
        _status = _offlineOnly
            ? 'Bu tilda offline speech paketi yo‘q. Til paketini qurilma sozlamalaridan tekshiring.'
            : 'Nutqni boshlash imkonsiz bo‘ldi.';
      });
    }
  }

  Future<void> _runLocalCommand(String phrase) async {
    final command = phrase.toLowerCase().trim();
    if (command.contains('chatni och') || command.contains('чатни оч') || command.contains('open chat') || command.contains('открой чат')) {
      widget.onNavigate(1);
      return;
    }
    if (command.contains('ovoz studiyasini och') || command.contains('voice studioni och') || command.contains('open voice studio') || command.contains('открой голосовую студию')) {
      widget.onNavigate(2);
      return;
    }
    if (command.contains('vazifalarni och') || command.contains('вазифаларни оч') || command.contains('task manager') || command.contains('open tasks') || command.contains('открой задачи')) {
      widget.onNavigate(27);
      return;
    }
    if (command.contains('vositalarni och') || command.contains('offline tools') || command.contains('open tools') || command.contains('открой инструменты')) {
      widget.onNavigate(5);
      return;
    }
    if (command.contains('api manager') || command.contains('open api manager')) {
      widget.onNavigate(18);
      return;
    }
    if (command.contains('sozlamalarni och') || command.contains('настройки открой') || command.contains('open settings')) {
      widget.onNavigate(22);
      return;
    }

    final addPrefixes = <String>[
      'vazifa qo‘sh',
      "vazifa qo'sh",
      'vazifa yarat',
      'задачу добавь',
      'add task',
      'добавь задачу',
    ];
    for (final prefix in addPrefixes) {
      if (command.startsWith(prefix)) {
        final title = phrase.substring(prefix.length).trim().replaceFirst(
              RegExp(r'^[,.:;\\- ]+'),
              '',
            );
        if (title.isNotEmpty) {
          await LocalTaskStore().addTask(title);
          if (!mounted) return;
          setState(() => _status = 'Vazifa offline saqlandi: $title');
          return;
        }
      }
    }
    if (mounted) {
      setState(() => _status =
          'Nutq matnga aylantirildi. Buyruq topilmadi; matnni chatga nusxalashingiz mumkin.');
    }
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    if (mounted) setState(() => _listening = false);
  }

  Future<void> _speak() async {
    final value = _text.text.trim();
    if (value.isEmpty) return;
    try {
      if (_selectedTtsLanguage != null) {
        await _tts.setLanguage(_selectedTtsLanguage!);
      }
      await _tts.setSpeechRate(_rate);
      await _tts.setPitch(_pitch);
      await _tts.setVolume(_volume);
      final voiceIndex = _selectedVoiceIndex;
      if (voiceIndex != null && voiceIndex < _ttsVoices.length) {
        await _tts.setVoice(Map<String, String>.from(
          _ttsVoices[voiceIndex].map((key, value) => MapEntry(key.toString(), value.toString())),
        ));
      }
      await _tts.speak(value);
      if (mounted) setState(() => _status = 'Matn qurilma ovoz engine’iga yuborildi');
    } catch (_) {
      if (mounted) setState(() => _status = 'Tanlangan til uchun TTS ovozi mavjud emas');
    }
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localeOptions = _speechLocales
        .map((locale) => DropdownMenuItem<String>(
              value: locale.localeId,
              child: Text('${locale.name} (${locale.localeId})'),
            ))
        .toList(growable: false);

    return ListView(
      padding: const EdgeInsets.all(17),
      children: [
        const Text('Voice Studio',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        const Text(
          'Qurilmadagi nutqni matnga aylantirish va matnni ovoz chiqarib o‘qish.',
          style: TextStyle(color: C.muted, fontSize: 11, height: 1.5),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: C.surface,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: C.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.mic_none_rounded, color: Color(0xFFD5AFFF)),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Speech to Text',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  if (_loading)
                    const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedLocale,
                isExpanded: true,
                items: localeOptions,
                onChanged: _loading || localeOptions.isEmpty
                    ? null
                    : (value) => setState(() => _selectedLocale = value),
                decoration: const InputDecoration(
                  labelText: 'Qurilmada mavjud nutq tili',
                  border: OutlineInputBorder(),
                ),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _offlineOnly,
                onChanged: (value) => setState(() => _offlineOnly = value),
                title: const Text('Faqat offline aniqlash',
                    style: TextStyle(fontSize: 12)),
                subtitle: const Text(
                  'Internetga murojaat qilmaslikni so‘raydi. Til paketi bo‘lishi shart.',
                  style: TextStyle(color: C.muted, fontSize: 9),
                ),
              ),
              const SizedBox(height: 7),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: !_speechReady
                      ? null
                      : _listening
                          ? _stopListening
                          : _startListening,
                  icon: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded),
                  label: Text(_listening ? 'Tinglashni to‘xtatish' : 'Gapirishni boshlash'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _listening ? C.amber : C.violet,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(_status,
                  style: const TextStyle(color: C.muted, fontSize: 10)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: C.surface,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: C.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(children: [
                Icon(Icons.graphic_eq_rounded, color: Color(0xFFD5AFFF)),
                SizedBox(width: 8),
                Text('Text to Speech',
                    style: TextStyle(fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 12),
              if (_ttsLanguages.isNotEmpty) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedTtsLanguage,
                  isExpanded: true,
                  items: _ttsLanguages
                      .map((language) => DropdownMenuItem<String>(
                            value: language,
                            child: Text('TTS: $language'),
                          ))
                      .toList(growable: false),
                  onChanged: (value) => setState(() => _selectedTtsLanguage = value),
                  decoration: const InputDecoration(
                    labelText: 'Ovoz tili',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              if (_ttsVoices.isNotEmpty) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: _selectedVoiceIndex,
                  isExpanded: true,
                  items: List<DropdownMenuItem<int>>.generate(
                    _ttsVoices.length,
                    (index) {
                      final voice = _ttsVoices[index];
                      final name = voice['name']?.toString() ?? 'Voice $index';
                      final locale = voice['locale']?.toString() ?? '';
                      return DropdownMenuItem<int>(
                        value: index,
                        child: Text('$name $locale',
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      );
                    },
                  ),
                  onChanged: (value) => setState(() => _selectedVoiceIndex = value),
                  decoration: const InputDecoration(
                    labelText: 'Ovoz profili',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              TextField(
                controller: _text,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: 'Ovoz chiqarib o‘qiladigan matn…',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              _VoiceSlider(
                label: 'Tezlik',
                value: _rate,
                min: .2,
                max: .8,
                onChanged: (value) => setState(() => _rate = value),
              ),
              _VoiceSlider(
                label: 'Ohang',
                value: _pitch,
                min: .5,
                max: 2,
                onChanged: (value) => setState(() => _pitch = value),
              ),
              _VoiceSlider(
                label: 'Ovoz balandligi',
                value: _volume,
                min: 0,
                max: 1,
                onChanged: (value) => setState(() => _volume = value),
              ),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _speak,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Eshitish'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Ovozni to‘xtatish',
                    onPressed: () => _tts.stop(),
                    icon: const Icon(Icons.stop_rounded),
                  ),
                ],
              ),
              Text(
                'TTS tillari: ${_ttsLanguages.length}; mahalliy ovoz profillari: ${_ttsVoices.length}. Faqat qurilmadagi mavjud offline ovozlar ro‘yxatga kiritiladi.',
                style: const TextStyle(color: C.muted, fontSize: 9),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const _VoiceInfo(),
      ],
    );
  }
}

class _VoiceSlider extends StatelessWidget {
  const _VoiceSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Row(children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 10))),
            Text(value.toStringAsFixed(2),
                style: const TextStyle(color: C.muted, fontSize: 9)),
          ]),
          Slider(value: value, min: min, max: max, onChanged: onChanged),
        ],
      );
}

class _VoiceInfo extends StatelessWidget {
  const _VoiceInfo();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: C.amber.withValues(alpha: .06),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: C.amber.withValues(alpha: .2)),
        ),
        child: const Text(
          'Offline ovoz buyruqlari: “chatni och”, “vazifalarni och”, “sozlamalarni och”, “vazifa qo‘sh [matn]”. Bu buyruqlar KYRON ichida ishlaydi; boshqa Android ilovalarini ochish uchun alohida Android integratsiyasi kerak. Barcha tillar har bir telefonda mavjud emas. Offline STT uchun til paketi, TTS uchun esa qurilmada o‘rnatilgan ovoz kerak. Tinglash faqat foydalanuvchi tugmani bosganda boshlanadi.',
          style: TextStyle(color: C.muted, fontSize: 10, height: 1.55),
        ),
      );
}
