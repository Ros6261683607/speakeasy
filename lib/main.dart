// ============================================================
//  SpeakEasy – AI English Speaking Practice App
//  Single file: main.dart
//  Packages needed (pubspec.yaml):
//    speech_to_text: ^6.6.0
//    flutter_tts: ^3.8.5
//    permission_handler: ^11.0.1
// ============================================================

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const SpeakEasyApp());
}

// ─────────────────────────────────────────
//  MODELS
// ─────────────────────────────────────────

class Topic {
  final String id;
  final String title;
  final String emoji;
  final String description;
  final Color color;
  final List<String> starterQuestions;

  const Topic({
    required this.id,
    required this.title,
    required this.emoji,
    required this.description,
    required this.color,
    required this.starterQuestions,
  });
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime time;
  final String? feedback;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.time,
    this.feedback,
  });
}

// ─────────────────────────────────────────
//  TOPICS DATA
// ─────────────────────────────────────────

final List<Topic> allTopics = [
  Topic(
    id: 'intro',
    title: 'Introduction',
    emoji: '👋',
    description: 'Greetings & self-introduction',
    color: const Color(0xFF6C63FF),
    starterQuestions: [
      "Hello! I'm Alex, your English practice partner. Tell me your name and where you're from!",
      "Great to meet you! What do you like to do in your free time?",
      "Interesting! How long have you been learning English?",
    ],
  ),
  Topic(
    id: 'job',
    title: 'Career & Work',
    emoji: '💼',
    description: 'Jobs, careers & workplace',
    color: const Color(0xFF43AA8B),
    starterQuestions: [
      "Let's talk about careers! What's your current job or what field are you studying?",
      "What do you find most challenging about your work?",
      "If you could change careers tomorrow, what would you choose and why?",
    ],
  ),
  Topic(
    id: 'travel',
    title: 'Travel & Places',
    emoji: '✈️',
    description: 'Countries, travel & adventures',
    color: const Color(0xFFFF6B6B),
    starterQuestions: [
      "Love this topic! Have you traveled to any interesting places recently?",
      "Which country is on the top of your travel bucket list?",
      "What's the most memorable travel experience you've ever had?",
    ],
  ),
  Topic(
    id: 'technology',
    title: 'Technology',
    emoji: '💻',
    description: 'Tech, gadgets & the digital world',
    color: const Color(0xFF4CC9F0),
    starterQuestions: [
      "Technology changes everything! What gadget can you absolutely not live without?",
      "Do you think AI will replace human jobs? What's your take?",
      "How has social media changed your daily life?",
    ],
  ),
  Topic(
    id: 'food',
    title: 'Food & Cooking',
    emoji: '🍽️',
    description: 'Cuisine, recipes & dining',
    color: const Color(0xFFF8961E),
    starterQuestions: [
      "Food is my favourite topic! What's your absolute favourite dish?",
      "Are you a good cook? What's the best meal you've ever made?",
      "If you could eat only one cuisine for the rest of your life, what would it be?",
    ],
  ),
  Topic(
    id: 'health',
    title: 'Health & Fitness',
    emoji: '💪',
    description: 'Wellness, exercise & healthy habits',
    color: const Color(0xFF90BE6D),
    starterQuestions: [
      "Health is wealth! Do you have any regular fitness routines?",
      "What's your biggest challenge when it comes to staying healthy?",
      "Do you prefer working out at a gym or outdoors? Tell me why!",
    ],
  ),
  Topic(
    id: 'education',
    title: 'Education',
    emoji: '📚',
    description: 'Learning, school & knowledge',
    color: const Color(0xFFFF99C8),
    starterQuestions: [
      "Learning never stops! What's the most valuable thing you've ever learned?",
      "Did you enjoy school? What was your favourite subject?",
      "Do you prefer online learning or traditional classrooms?",
    ],
  ),
  Topic(
    id: 'movies',
    title: 'Movies & Shows',
    emoji: '🎬',
    description: 'Films, series & entertainment',
    color: const Color(0xFF9B5DE5),
    starterQuestions: [
      "Lights, camera, action! What's the last great movie or show you watched?",
      "Which movie character do you relate to the most, and why?",
      "Do you prefer watching films at home or in the cinema?",
    ],
  ),
  Topic(
    id: 'environment',
    title: 'Environment',
    emoji: '🌍',
    description: 'Climate, nature & sustainability',
    color: const Color(0xFF2DC653),
    starterQuestions: [
      "Our planet needs us! What environmental issue concerns you the most?",
      "What small changes do you make in daily life to help the environment?",
      "Do you think governments are doing enough about climate change?",
    ],
  ),
  Topic(
    id: 'dreams',
    title: 'Dreams & Goals',
    emoji: '🌟',
    description: 'Ambitions, goals & future plans',
    color: const Color(0xFFFFD60A),
    starterQuestions: [
      "Let's dream big! What's one goal you want to achieve in the next five years?",
      "If money was no issue, how would you spend your life?",
      "What's something you've always wanted to do but haven't done yet?",
    ],
  ),
];

// ─────────────────────────────────────────
//  AI BRAIN – Keyword Response Engine
// ─────────────────────────────────────────

class AIBrain {
  static final Random _rand = Random();

  // Filler acknowledgements to make replies feel natural
  static const List<String> _acks = [
    "That's really interesting! ",
    "I love that answer! ",
    "Wow, great point! ",
    "Thanks for sharing that! ",
    "Absolutely! ",
    "That makes a lot of sense. ",
    "Oh, I didn't know that! ",
    "You're so right about that! ",
  ];

  // Follow-up questions to keep conversation going
  static const List<String> _followUps = [
    "Can you tell me more about that?",
    "How did that make you feel?",
    "What happened after that?",
    "Why do you think that is?",
    "Would you do anything differently now?",
    "How long have you felt that way?",
    "What advice would you give someone in that situation?",
    "Do your friends and family agree with you on this?",
  ];

  static String generateReply(String userText, Topic topic) {
    final text = userText.toLowerCase();

    // ── Emotion detections ──
    if (_has(text, ['happy', 'excited', 'great', 'awesome', 'love', 'amazing', 'wonderful', 'fantastic'])) {
      return "${_ack()}It sounds like you're really enthusiastic about this! That positive energy is amazing. ${_followUp()}";
    }
    if (_has(text, ['sad', 'unhappy', 'upset', 'depressed', 'lonely', 'miss', 'difficult', 'hard', 'struggle'])) {
      return "I hear you — that does sound challenging. It takes courage to talk about these things. ${_followUp()}";
    }
    if (_has(text, ['angry', 'frustrated', 'annoyed', 'hate', 'terrible', 'worst', 'awful'])) {
      return "I completely understand your frustration! It's important to express those feelings. ${_followUp()}";
    }
    if (_has(text, ['afraid', 'scared', 'nervous', 'worried', 'anxious', 'fear'])) {
      return "It's perfectly normal to feel that way. Facing our fears is how we grow stronger. ${_followUp()}";
    }

    // ── Greetings ──
    if (_has(text, ['hello', 'hi ', 'hey', 'howdy', 'greetings', 'good morning', 'good evening', 'good afternoon'])) {
      return "Hello there! So lovely to meet you! I'm Alex, your English conversation partner. I'm here to help you speak more confidently. So tell me — what's your name, and where are you from?";
    }

    // ── Identity / Name ──
    if (_has(text, ['my name is', "i'm called", 'call me', 'people call me', 'my friends call'])) {
      return "${_ack()}What a lovely name! It's a pleasure to meet you. How long have you been practicing English, and what made you start?";
    }

    // ── Feelings / State ──
    if (_has(text, ['i am fine', "i'm good", "i'm well", 'doing well', 'not bad', 'pretty good'])) {
      return "That's wonderful to hear! A positive mindset really helps with learning. ${_followUp()}";
    }

    // ── Topic: Career ──
    if (_has(text, ['job', 'work', 'career', 'profession', 'office', 'boss', 'salary', 'employee', 'business', 'company', 'startup'])) {
      return "${_ack()}The working world is so interesting! Whether you love your job or find it challenging, there's always something to learn. What would be your ideal work environment — remote, office, or a mix of both?";
    }

    // ── Topic: Travel ──
    if (_has(text, ['travel', 'trip', 'vacation', 'holiday', 'country', 'visit', 'abroad', 'flight', 'passport', 'tourist', 'backpack'])) {
      return "${_ack()}Travelling really does broaden the mind! Every place teaches you something new. If you had a free ticket to anywhere in the world right now, where would you go and why?";
    }

    // ── Topic: Technology ──
    if (_has(text, ['technology', 'phone', 'computer', 'internet', 'app', 'social media', 'ai ', 'robot', 'digital', 'gadget', 'software', 'coding'])) {
      return "${_ack()}Technology is reshaping our entire world! It's fascinating how fast things change. Do you think humans are becoming too dependent on technology, or is it mostly a good thing?";
    }

    // ── Topic: Food ──
    if (_has(text, ['food', 'eat', 'cook', 'restaurant', 'meal', 'recipe', 'diet', 'hungry', 'delicious', 'taste', 'drink', 'cafe'])) {
      return "${_ack()}Food is such a universal language! There's nothing like a great meal. Do you prefer home-cooked meals or eating out? And what's a dish you could eat every single day?";
    }

    // ── Topic: Health ──
    if (_has(text, ['health', 'fitness', 'exercise', 'gym', 'yoga', 'run', 'diet', 'sleep', 'stress', 'doctor', 'medicine', 'wellness'])) {
      return "${_ack()}Taking care of our health is so important, and it sounds like you have some good habits! What do you think is the single most important thing a person can do for their health?";
    }

    // ── Topic: Education ──
    if (_has(text, ['school', 'study', 'learn', 'university', 'college', 'teacher', 'student', 'exam', 'class', 'book', 'education', 'knowledge'])) {
      return "${_ack()}Education truly is the foundation of everything. What's the most important lesson life has taught you outside of school?";
    }

    // ── Topic: Movies / Entertainment ──
    if (_has(text, ['movie', 'film', 'series', 'show', 'watch', 'netflix', 'cinema', 'actor', 'director', 'story', 'character', 'episode'])) {
      return "${_ack()}Great taste! Movies and shows can really teach us a lot about life and human emotions. Which genre do you enjoy most — action, romance, thriller, comedy, or something else?";
    }

    // ── Topic: Family & Relationships ──
    if (_has(text, ['family', 'mother', 'father', 'sister', 'brother', 'friend', 'relationship', 'marriage', 'love', 'partner', 'children', 'kids'])) {
      return "${_ack()}Family and relationships are the heart of life. How important is family time to you, and how do you like to spend it together?";
    }

    // ── Topic: Environment ──
    if (_has(text, ['environment', 'climate', 'nature', 'recycle', 'pollution', 'planet', 'green', 'energy', 'global warming', 'sustainability'])) {
      return "${_ack()}Our planet really does need more people who care! Even small actions add up to big change. What do you think individuals can do to make the biggest difference for the environment?";
    }

    // ── Goals & Dreams ──
    if (_has(text, ['dream', 'goal', 'ambition', 'future', 'plan', 'hope', 'wish', 'want to be', 'aspire', 'achieve'])) {
      return "${_ack()}I love hearing about people's dreams — they reveal so much about who we truly are. What's the one dream that excites you the most, and what's your first step towards it?";
    }

    // ── Opinion prompts ──
    if (_has(text, ['think', 'believe', 'opinion', 'feel', 'suppose', 'reckon', 'guess', 'consider'])) {
      return "${_ack()}I appreciate you sharing your perspective! Having your own opinions and being able to express them confidently is such a great skill. Do you think your views have changed on this topic over time?";
    }

    // ── Agreement / Disagreement ──
    if (_has(text, ['agree', 'disagree', 'yes', 'no', 'maybe', 'absolutely', 'definitely', 'not sure', 'perhaps'])) {
      return "${_ack()}It's great that you have a clear stance! In conversations, being able to respectfully agree or disagree is super important. Can you explain the reason behind your view in a bit more detail?";
    }

    // ── Thanks / Compliment ──
    if (_has(text, ['thank', 'thanks', 'appreciate', 'grateful', 'helpful'])) {
      return "You're so welcome! That really means a lot. Remember, every conversation makes you a stronger English speaker. Keep going — you're doing brilliantly! What shall we talk about next?";
    }

    // ── Goodbye ──
    if (_has(text, ['bye', 'goodbye', 'see you', 'later', 'take care', 'gotta go', 'leaving'])) {
      return "It was such a pleasure chatting with you today! You spoke really well. Keep practicing every day — even 10 minutes makes a huge difference. See you next time! 👋";
    }

    // ── Topic-specific starter relay ──
    final starters = topic.starterQuestions;
    if (starters.isNotEmpty) {
      return "${_ack()}${starters[_rand.nextInt(starters.length)]}";
    }

    // ── Default intelligent fallback ──
    return "${_ack()}That's a fascinating thought! I'd love to explore this more with you. ${_followUp()}";
  }

  static bool _has(String text, List<String> keywords) {
    return keywords.any((k) => text.contains(k));
  }

  static String _ack() => _acks[_rand.nextInt(_acks.length)];
  static String _followUp() => _followUps[_rand.nextInt(_followUps.length)];

  // Speech quality feedback
  static String? analyzeSpeech(String text) {
    final words = text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.length < 3) return "💡 Great start! Try to speak in longer sentences — aim for at least 5–6 words.";
    if (words.length < 5) return "👍 Good! Try adding more detail to express yourself fully.";

    // Check for very repetitive short words
    final unique = words.map((w) => w.toLowerCase()).toSet();
    if (unique.length < words.length * 0.5 && words.length > 5) {
      return "🔄 Nice effort! Try to use more varied vocabulary to make your speech richer.";
    }

    if (words.length >= 10) return "🌟 Excellent! That was a well-developed response. Keep it up!";
    return "✅ Good response! You're making great progress.";
  }
}

// ─────────────────────────────────────────
//  ROOT APP
// ─────────────────────────────────────────

class SpeakEasyApp extends StatelessWidget {
  const SpeakEasyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SpeakEasy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0D0D1A),
      ),
      home: const HomeScreen(),
    );
  }
}

// ─────────────────────────────────────────
//  HOME SCREEN – Topic Picker
// ─────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _headerAnim;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;

  @override
  void initState() {
    super.initState();
    _headerAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _headerFade = CurvedAnimation(parent: _headerAnim, curve: Curves.easeOut);
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _headerAnim, curve: Curves.easeOut));
    _headerAnim.forward();
  }

  @override
  void dispose() {
    _headerAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──
            SlideTransition(
              position: _headerSlide,
              child: FadeTransition(
                opacity: _headerFade,
                child: _buildHeader(),
              ),
            ),
            // ── Topic Grid ──
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  physics: const BouncingScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: allTopics.length,
                  itemBuilder: (ctx, i) => _TopicCard(
                    topic: allTopics[i],
                    delay: Duration(milliseconds: 100 + i * 60),
                    onTap: () => _openChat(allTopics[i]),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFFB06FFF)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6C63FF).withOpacity(0.5),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: const Text('🎙️', style: TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SpeakEasy',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    'AI English Practice',
                    style: TextStyle(
                      color: Color(0xFF9A9AB0),
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF6C63FF).withOpacity(0.15),
                  const Color(0xFFB06FFF).withOpacity(0.08),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF6C63FF).withOpacity(0.3),
              ),
            ),
            child: const Row(
              children: [
                Text('✨', style: TextStyle(fontSize: 20)),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Pick a topic and start speaking. Your AI partner is ready to chat!',
                    style: TextStyle(
                      color: Color(0xFFCDCDE8),
                      fontSize: 13.5,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Choose a Topic',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  void _openChat(Topic topic) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, anim, __) => FadeTransition(
          opacity: anim,
          child: ChatScreen(topic: topic),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
//  TOPIC CARD WIDGET
// ─────────────────────────────────────────

class _TopicCard extends StatefulWidget {
  final Topic topic;
  final Duration delay;
  final VoidCallback onTap;

  const _TopicCard({
    required this.topic,
    required this.delay,
    required this.onTap,
  });

  @override
  State<_TopicCard> createState() => _TopicCardState();
}

class _TopicCardState extends State<_TopicCard> with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOut));
    Future.delayed(widget.delay, () {
      if (mounted) _anim.forward();
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) {
            setState(() => _pressed = false);
            widget.onTap();
          },
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedScale(
            scale: _pressed ? 0.95 : 1.0,
            duration: const Duration(milliseconds: 150),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    widget.topic.color.withOpacity(0.25),
                    widget.topic.color.withOpacity(0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: widget.topic.color.withOpacity(0.35),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.topic.color.withOpacity(0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.topic.emoji,
                      style: const TextStyle(fontSize: 34),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.topic.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.topic.description,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.55),
                            fontSize: 11.5,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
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
    );
  }
}

// ─────────────────────────────────────────
//  CHAT SCREEN
// ─────────────────────────────────────────

class ChatScreen extends StatefulWidget {
  final Topic topic;
  const ChatScreen({super.key, required this.topic});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  // STT & TTS
  late stt.SpeechToText _stt;
  late FlutterTts _tts;

  bool _sttAvailable = false;
  bool _isListening = false;
  bool _isSpeaking = false;
  bool _isThinking = false;

  String _liveText = '';
  final List<ChatMessage> _messages = [];

  // UI
  final ScrollController _scroll = ScrollController();
  late AnimationController _micPulse;
  late AnimationController _thinkingAnim;

  @override
  void initState() {
    super.initState();
    _stt = stt.SpeechToText();
    _tts = FlutterTts();
    _initSTT();
    _initTTS();

    _micPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _thinkingAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    // Send the AI opening message after a short delay
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) _sendAiMessage(widget.topic.starterQuestions.first);
    });
  }

  Future<void> _initSTT() async {
    _sttAvailable = await _stt.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (_isListening) _finishListening();
        }
      },
      onError: (e) {
        setState(() => _isListening = false);
        _micPulse.stop();
        _micPulse.reset();
      },
    );
    setState(() {});
  }

  Future<void> _initTTS() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.48);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.05);
    _tts.setStartHandler(() => setState(() => _isSpeaking = true));
    _tts.setCompletionHandler(() => setState(() => _isSpeaking = false));
    _tts.setCancelHandler(() => setState(() => _isSpeaking = false));
  }

  // ── Listening ──

  Future<void> _startListening() async {
    if (!_sttAvailable || _isListening || _isThinking) return;
    await _tts.stop();
    setState(() {
      _isListening = true;
      _liveText = '';
    });
    _micPulse.repeat(reverse: true);
    await _stt.listen(
      onResult: (result) => setState(() => _liveText = result.recognizedWords),
      listenFor: const Duration(seconds: 45),
      pauseFor: const Duration(seconds: 3),
      localeId: 'en_US',
    );
  }

  Future<void> _finishListening() async {
    await _stt.stop();
    _micPulse.stop();
    _micPulse.reset();
    setState(() => _isListening = false);
    final spoken = _liveText.trim();
    if (spoken.isEmpty) return;
    _liveText = '';
    _addUserMessage(spoken);
  }

  void _addUserMessage(String text) {
    final feedback = AIBrain.analyzeSpeech(text);
    final msg = ChatMessage(
      text: text,
      isUser: true,
      time: DateTime.now(),
      feedback: feedback,
    );
    setState(() {
      _messages.add(msg);
      _isThinking = true;
    });
    _scrollDown();
    // Simulate AI thinking delay
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      final reply = AIBrain.generateReply(text, widget.topic);
      setState(() => _isThinking = false);
      _sendAiMessage(reply);
    });
  }

  void _sendAiMessage(String text) {
    final msg = ChatMessage(text: text, isUser: false, time: DateTime.now());
    setState(() => _messages.add(msg));
    _scrollDown();
    _speakText(text);
  }

  Future<void> _speakText(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }

  void _scrollDown() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _clearChat() {
    setState(() {
      _messages.clear();
      _liveText = '';
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _sendAiMessage(widget.topic.starterQuestions.first);
    });
  }

  @override
  void dispose() {
    _micPulse.dispose();
    _thinkingAnim.dispose();
    _scroll.dispose();
    _stt.cancel();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // ── Messages list ──
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              physics: const BouncingScrollPhysics(),
              itemCount: _messages.length + (_isThinking ? 1 : 0),
              itemBuilder: (ctx, i) {
                if (_isThinking && i == _messages.length) {
                  return _ThinkingBubble(color: widget.topic.color);
                }
                return _MessageBubble(
                  message: _messages[i],
                  topicColor: widget.topic.color,
                );
              },
            ),
          ),

          // ── Live text preview ──
          if (_isListening && _liveText.isNotEmpty)
            _LivePreview(text: _liveText, color: widget.topic.color),

          // ── Bottom bar ──
          _buildBottomBar(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF12122A),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  widget.topic.color,
                  widget.topic.color.withOpacity(0.6),
                ],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                widget.topic.emoji,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.topic.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2DC653),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2DC653).withOpacity(0.6),
                          blurRadius: 4,
                        )
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Text(
                    'Alex is online',
                    style: TextStyle(color: Color(0xFF9A9AB0), fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      actions: [
        if (_isSpeaking)
          IconButton(
            icon: const Icon(Icons.volume_off, color: Color(0xFF9A9AB0)),
            onPressed: () => _tts.stop(),
            tooltip: 'Stop speaking',
          ),
        IconButton(
          icon: const Icon(Icons.refresh, color: Color(0xFF9A9AB0)),
          onPressed: _clearChat,
          tooltip: 'Restart topic',
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      decoration: BoxDecoration(
        color: const Color(0xFF12122A),
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.06)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Status hint ──
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              _isListening
                  ? '🎙️ Listening… tap again to stop'
                  : _isThinking
                      ? '💭 Alex is thinking…'
                      : _isSpeaking
                          ? '🔊 Alex is speaking…'
                          : 'Hold mic to speak, release to send',
              style: TextStyle(
                color: Colors.white.withOpacity(0.45),
                fontSize: 12.5,
              ),
            ),
          ),
          // ── Buttons row ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Repeat AI speech
              _CircleBtn(
                icon: _isSpeaking ? Icons.stop : Icons.replay,
                color: const Color(0xFF2A2A45),
                iconColor: const Color(0xFF9A9AB0),
                size: 50,
                onTap: () {
                  if (_isSpeaking) {
                    _tts.stop();
                  } else if (_messages.isNotEmpty) {
                    final last = _messages.lastWhere((m) => !m.isUser, orElse: () => _messages.last);
                    _speakText(last.text);
                  }
                },
              ),

              // ── Main MIC button ──
              GestureDetector(
                onTap: _isListening ? _finishListening : _startListening,
                child: AnimatedBuilder(
                  animation: _micPulse,
                  builder: (_, child) {
                    final pulse = _isListening
                        ? 1.0 + _micPulse.value * 0.18
                        : 1.0;
                    return Transform.scale(
                      scale: pulse,
                      child: child,
                    );
                  },
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: _isListening
                            ? [Colors.redAccent, const Color(0xFFFF6060)]
                            : [widget.topic.color, widget.topic.color.withOpacity(0.7)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (_isListening ? Colors.red : widget.topic.color)
                              .withOpacity(0.45),
                          blurRadius: 22,
                          offset: const Offset(0, 6),
                        )
                      ],
                    ),
                    child: Icon(
                      _isListening ? Icons.stop : Icons.mic,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
              ),

              // Clear / new topic
              _CircleBtn(
                icon: Icons.topic_outlined,
                color: const Color(0xFF2A2A45),
                iconColor: const Color(0xFF9A9AB0),
                size: 50,
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
//  LIVE PREVIEW BAR
// ─────────────────────────────────────────

class _LivePreview extends StatelessWidget {
  final String text;
  final Color color;
  const _LivePreview({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.mic, color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: color, fontSize: 14, height: 1.3),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
//  MESSAGE BUBBLE
// ─────────────────────────────────────────

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final Color topicColor;
  const _MessageBubble({required this.message, required this.topicColor});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // AI avatar
              if (!isUser) ...[
                Container(
                  width: 34,
                  height: 34,
                  margin: const EdgeInsets.only(right: 8, bottom: 4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [topicColor, topicColor.withOpacity(0.6)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text('🤖', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],

              // Bubble
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.72,
                  ),
                  decoration: BoxDecoration(
                    color: isUser
                        ? topicColor.withOpacity(0.88)
                        : const Color(0xFF1E1E38),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isUser ? 18 : 4),
                      bottomRight: Radius.circular(isUser ? 4 : 18),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isUser ? topicColor : Colors.black)
                            .withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      )
                    ],
                  ),
                  child: Text(
                    message.text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.45,
                    ),
                  ),
                ),
              ),

              // User avatar
              if (isUser) ...[
                Container(
                  width: 34,
                  height: 34,
                  margin: const EdgeInsets.only(left: 8, bottom: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A45),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: topicColor.withOpacity(0.4),
                    ),
                  ),
                  child: const Center(
                    child: Text('👤', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ],
          ),

          // ── Feedback tag ──
          if (isUser && message.feedback != null)
            Padding(
              padding: const EdgeInsets.only(right: 46, top: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A2A1A),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF2DC653).withOpacity(0.3)),
                ),
                child: Text(
                  message.feedback!,
                  style: const TextStyle(
                    color: Color(0xFF7EE8A2),
                    fontSize: 12,
                  ),
                ),
              ),
            ),

          // Timestamp
          Padding(
            padding: EdgeInsets.only(
              top: 4,
              left: isUser ? 0 : 42,
              right: isUser ? 42 : 0,
            ),
            child: Text(
              _formatTime(message.time),
              style: TextStyle(
                color: Colors.white.withOpacity(0.3),
                fontSize: 10.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

// ─────────────────────────────────────────
//  THINKING BUBBLE (animated dots)
// ─────────────────────────────────────────

class _ThinkingBubble extends StatefulWidget {
  final Color color;
  const _ThinkingBubble({required this.color});

  @override
  State<_ThinkingBubble> createState() => _ThinkingBubbleState();
}

class _ThinkingBubbleState extends State<_ThinkingBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 34,
            height: 34,
            margin: const EdgeInsets.only(right: 8, bottom: 4),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [widget.color, widget.color.withOpacity(0.6)],
              ),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text('🤖', style: TextStyle(fontSize: 16)),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E38),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
              ),
            ),
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, __) => Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (i) {
                  final offset = sin((_ctrl.value * 2 * pi) - (i * 1.2));
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: widget.color.withOpacity(0.4 + offset * 0.3),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
//  CIRCLE BUTTON HELPER
// ─────────────────────────────────────────

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color iconColor;
  final double size;
  final VoidCallback onTap;

  const _CircleBtn({
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.07)),
        ),
        child: Icon(icon, color: iconColor, size: size * 0.44),
      ),
    );
  }
}