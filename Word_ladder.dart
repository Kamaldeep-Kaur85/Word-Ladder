import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const WordLadderApp());
}

class WordLadderApp extends StatelessWidget {
  const WordLadderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Word Ladder',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F7FC),
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random random = Random();
  final TextEditingController controller = TextEditingController();
  final FocusNode focusNode = FocusNode();

  // WORD BANK

  final Set<String> words = {
    'CAT',
    'COT',
    'DOT',
    'DOG',
    'COG',
    'LOG',
    'LOT',
    'HOT',
    'HAT',
    'BAT',
    'BAD',
    'BED',
    'RED',
    'ROD',
    'POD',
    'POP',
    'POT',
    'TOP',
    'COP',
    'CAP',
    'CAN',
    'MAN',
    'MAT',
    'MAP',
    'RAP',
    'RAT',
    'RAN',
    'SAT',
    'SIT',
    'SIP',
    'TIP',
    'TAP',
    'TAN',
    'TEN',
    'TON',
    'NOT',
    'NOD',
    'GOD',
    'GOT',
    'GET',
    'BET',
    'HOG',
    'HOP',
    'MOP',
    'MET',
    'PAT',
    'PAN',
    'PIN',
    'SIN',
    'SUN',
    'FUN',
    'FAN',
    'FIN',
    'BIN',
    'BIG',
    'DIG',
    'FIG',
    'FIT',
    'FAT',

    'COLD',
    'CORD',
    'CARD',
    'WARD',
    'WARM',
    'GOLD',
    'BOLD',
    'BOLT',
    'BOOT',
    'BOOK',
    'COOK',
    'COOL',
    'FOOL',
    'FOOD',
    'GOOD',
    'HEAD',
    'HEAL',
    'TEAL',
    'TELL',
    'TALL',
    'TAIL',
    'HAIL',
    'HALL',
    'BALL',
    'BELL',
    'BELT',
    'MELT',
    'MALT',
    'SALT',
    'SAND',
    'HAND',
    'LAND',
    'BAND',
    'BEND',
    'SEND',
    'SENT',
    'TENT',
    'RENT',
    'REST',
    'BEST',
    'WEST',
    'TEST',
    'TEXT',
    'NEXT',
    'NEST',
    'FAST',
    'LAST',
    'PAST',
    'CAST',
    'COST',
    'MOST',
    'HOST',
    'POST',
    'LOST',
    'LIST',
    'FIST',
    'FISH',
    'DISH',
    'WISH',
    'WASH',
    'CASH',
    'DASH',
    'BARN',
    'BORN',
    'CORN',
    'CORK',
    'PORK',
    'PARK',
    'DARK',
    'MARK',
    'MAKE',
    'TAKE',
    'BAKE',
    'CAKE',
    'LAKE',
    'LIKE',
    'BIKE',
    'HIKE',
    'HIDE',
    'WIDE',
    'WIFE',
    'LIFE',
    'LIVE',
    'LOVE',
    'HAVE',
    'HATE',
    'MATE',
    'GATE',
    'DATE',
    'SHIP',
    'SHOP',
    'SHOT',
    'SPOT',
    'SLOT',
    'PLOT',
    'DROP',
    'STOP',
    'STEP',
    'STEM',
    'SEEM',
    'SEEN',
    'BEEN',
    'BEAR',
    'FEAR',
    'HEAR',
    'NEAR',
    'YEAR',
    'DEAR',
    'GEAR',
    'FIRE',
    'FINE',
    'LINE',
    'MINE',
    'MIND',
    'WIND',
    'WINE',
    'PINE',
    'PINK',
    'SINK',
    'SING',
    'RING',
    'KING',
    'WING',
    'LONG',
    'SONG',
    'SUNG',
    'RUNG',
    'RANG',
    'SANG',
  };

  // GAME DATA

  String page = 'home';

  int currentLevel = 1;
  int selectedLevel = 1;
  int totalScore = 0;
  int moves = 0;
  int mistakes = 0;

  bool completed = false;
  bool gameOver = false;
  bool checking = false;
  bool hintVisible = false;
  bool isReplay = false;

  String message = '';

  String? hintWord;

  List<String> solutionPath = [];
  List<String> playedWords = [];

  final Map<int, List<String>> levelPaths = {};
  final Set<int> completedLevels = {};
  final Map<String, bool> dictionaryCache = {};

  String get startWord => solutionPath.first;
  String get targetWord => solutionPath.last;
  String get currentWord => playedWords.last;

  int get chances => mistakes >= 5 ? 0 : 5 - mistakes;

  int get score {
    final result = 100 - mistakes * 10;
    return result < 0 ? 0 : result;
  }

  @override
  void initState() {
    super.initState();
    ensureLevel(1);
  }

  // CHECK LETTER DIFFERENCES

  int differences(String a, String b) {
    if (a.length != b.length) return 999;

    int count = 0;

    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) count++;
    }

    return count;
  }

  // FIND WORD PATH USING BFS

  List<String> findPath(String start, String target) {
    if (start.length != target.length) return [];
    if (start == target) return [start];

    final queue = <String>[start];
    final visited = <String>{start};
    final parent = <String, String>{};

    int index = 0;

    while (index < queue.length) {
      final current = queue[index];
      index++;

      for (final next in words) {
        if (!visited.contains(next) && differences(current, next) == 1) {
          visited.add(next);
          parent[next] = current;

          if (next == target) {
            final path = <String>[target];
            String word = target;

            while (word != start) {
              word = parent[word]!;
              path.add(word);
            }

            return path.reversed.toList();
          }

          queue.add(next);
        }
      }
    }

    return [];
  }

  // GENERATE LEVEL

  List<String> createLevel(int number) {
    final wordList = words.toList()..shuffle(random);

    final int minimum = (2 + number ~/ 5).clamp(2, 5).toInt();

    final int maximum = (5 + number ~/ 3).clamp(5, 8).toInt();

    for (int attempt = 0; attempt < 200; attempt++) {
      final start = wordList[random.nextInt(wordList.length)];
      final target = wordList[random.nextInt(wordList.length)];

      if (start == target || start.length != target.length) {
        continue;
      }

      final path = findPath(start, target);

      if (path.length >= minimum + 1 && path.length <= maximum + 1) {
        return path;
      }
    }

    // FALLBACK LEVELS

    final fallbacks = [
      ['CAT', 'COT', 'DOT', 'DOG'],
      ['COLD', 'CORD', 'CARD', 'WARD', 'WARM'],
      ['HEAD', 'HEAL', 'TEAL', 'TELL', 'TALL'],
    ];

    return List<String>.from(fallbacks[(number - 1) % fallbacks.length]);
  }

  // SAVE GENERATED LEVEL

  void ensureLevel(int number) {
    if (!levelPaths.containsKey(number)) {
      levelPaths[number] = createLevel(number);
    }
  }

  // OPEN LEVEL

  void loadLevel(int number, {bool replay = false}) {
    ensureLevel(number);

    setState(() {
      selectedLevel = number;
      isReplay = replay;

      solutionPath = List<String>.from(levelPaths[number]!);
      playedWords = [solutionPath.first];

      moves = 0;
      mistakes = 0;

      completed = false;
      gameOver = false;
      checking = false;
      hintVisible = false;
      hintWord = null;

      controller.clear();

      message = 'Transform $startWord into $targetWord!';
      page = 'game';
    });
  }

  // ONLINE ENGLISH DICTIONARY

  Future<bool> isValidWord(String word) async {
    if (dictionaryCache.containsKey(word)) {
      return dictionaryCache[word]!;
    }

    final uri = Uri.https(
      'api.dictionaryapi.dev',
      '/api/v2/entries/en/${word.toLowerCase()}',
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final valid = data is List && data.isNotEmpty;

      dictionaryCache[word] = valid;
      return valid;
    }

    if (response.statusCode == 404) {
      dictionaryCache[word] = false;
      return false;
    }

    throw Exception('Dictionary unavailable');
  }

  // SUBMIT WORD

  Future<void> submitWord() async {
    if (checking || completed || gameOver) return;

    final entered = controller.text.trim().toUpperCase();

    if (entered.length != currentWord.length) {
      setState(() {
        message = 'Enter exactly ${currentWord.length} letters!';
      });
      return;
    }

    if (!RegExp(r'^[A-Z]+$').hasMatch(entered)) {
      setState(() {
        message = 'Enter English letters only!';
      });
      return;
    }

    if (differences(currentWord, entered) != 1) {
      setState(() {
        message = 'Change exactly ONE letter!';
      });
      return;
    }

    setState(() {
      checking = true;
      message = 'Checking dictionary...';
    });

    try {
      final valid = await isValidWord(entered);

      if (!mounted) return;

      if (!valid) {
        setState(() {
          checking = false;
          mistakes++;
          controller.clear();

          if (mistakes >= 5) {
            gameOver = true;
            message = 'No chances left!';
          } else {
            message = 'Not a valid English word!';
          }
        });

        return;
      }

      bool won = false;

      setState(() {
        playedWords.add(entered);
        moves++;

        checking = false;
        hintVisible = false;
        hintWord = null;
        controller.clear();

        if (entered == targetWord) {
          completed = true;
          won = true;

          // SAVE COMPLETION ONLY ONCE

          final firstCompletion = completedLevels.add(selectedLevel);

          if (firstCompletion) {
            totalScore += score;
          }

          // UNLOCK NEXT LEVEL

          if (selectedLevel == currentLevel) {
            currentLevel = selectedLevel + 1;
            ensureLevel(currentLevel);
          }

          message = 'Level completed!';
        } else {
          message = 'Valid word! Keep going!';
        }
      });

      if (won && mounted) {
        await showCompletionDialog();
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        checking = false;
        message = 'Dictionary unavailable. Check internet!';
      });
    }
  }

  // COMPLETION POPUP

  Future<void> showCompletionDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: const Color(0xFFFAF9FF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Amazing! Level completed!',
                  style: TextStyle(fontSize: 14, color: Color(0xFF51458E)),
                ),

                const SizedBox(height: 20),

                const Icon(
                  Icons.emoji_events,
                  size: 58,
                  color: Color(0xFFFFC928),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Level Completed!',
                  style: TextStyle(
                    fontSize: 21,
                    color: Color(0xFF58AB65),
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'Score: $score / 100',
                  style: const TextStyle(fontSize: 15, color: Colors.black87),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();

                      setState(() {
                        page = 'levels';
                      });
                    },
                    child: const Text('BACK TO LEVELS'),
                  ),
                ),

                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      loadLevel(currentLevel);
                    },
                    icon: const Icon(Icons.arrow_forward, size: 17),
                    label: const Text('PLAY NEXT LEVEL'),
                  ),
                ),

                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();

                      loadLevel(
                        selectedLevel,
                        replay: completedLevels.contains(selectedLevel),
                      );
                    },
                    icon: const Icon(Icons.refresh, size: 17),
                    label: const Text('RESTART LEVEL'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // HINT

  void showHint() {
    if (checking || completed || gameOver) return;

    final path = findPath(currentWord, targetWord);

    setState(() {
      hintVisible = true;

      if (path.length > 1) {
        hintWord = path[1];
        message = 'Your next word is ${path[1]}';
      } else {
        hintWord = null;
        message = 'No hint available!';
      }
    });
  }

  // RESTART

  void restartLevel() {
    loadLevel(selectedLevel, replay: completedLevels.contains(selectedLevel));
  }

  // HOME SCREEN

  Widget homeScreen() {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.extension_rounded,
                size: 85,
                color: Color(0xFF7866DB),
              ),

              const SizedBox(height: 12),

              const Text(
                'WORD LADDER',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF51458E),
                  letterSpacing: 2,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Change one letter at a time\nand reach the target word!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 35),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepPurple.withOpacity(0.08),
                      blurRadius: 15,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'YOUR PROGRESS',
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 1.5,
                        color: Colors.black54,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      'Level $currentLevel',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF7866DB),
                      ),
                    ),

                    const SizedBox(height: 15),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text(
                              '${completedLevels.length}',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                            const Text('Completed'),
                          ],
                        ),

                        Column(
                          children: [
                            Text(
                              '$totalScore',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                            const Text('Total Score'),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: () => loadLevel(currentLevel),
                  icon: const Icon(Icons.play_arrow),
                  label: Text(
                    'PLAY LEVEL $currentLevel',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7866DB),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      page = 'levels';
                    });
                  },
                  icon: const Icon(Icons.grid_view_rounded),
                  label: const Text('VIEW ALL LEVELS'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF7866DB),
                    side: const BorderSide(color: Color(0xFF7866DB)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // LEVEL LEGEND

  Widget legendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  // LEVEL SELECTION SCREEN

  Widget levelsScreen() {
    final int count = currentLevel + 20 > 100 ? currentLevel + 20 : 100;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      page = 'home';
                    });
                  },
                  icon: const Icon(Icons.arrow_back),
                ),

                const Expanded(
                  child: Text(
                    'Choose Your Level',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF51458E),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                legendItem(Colors.green, 'Completed'),
                legendItem(const Color(0xFF7866DB), 'Current'),
                legendItem(Colors.grey, 'Locked'),
              ],
            ),
          ),

          const SizedBox(height: 15),

          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(18),
              itemCount: count,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                final int number = index + 1;

                final bool isDone = completedLevels.contains(number);

                final bool isCurrent = number == currentLevel;

                final bool isLocked = number > currentLevel;

                final Color tileColor = isDone
                    ? const Color(0xFF54B77B)
                    : isCurrent
                    ? const Color(0xFF7866DB)
                    : Colors.grey.shade300;

                return InkWell(
                  borderRadius: BorderRadius.circular(13),
                  onTap: isLocked
                      ? null
                      : () {
                          loadLevel(number, replay: isDone);
                        },
                  child: Container(
                    decoration: BoxDecoration(
                      color: tileColor,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isDone
                              ? Icons.check_circle
                              : isLocked
                              ? Icons.lock
                              : Icons.play_circle_fill,
                          color: isLocked ? Colors.black45 : Colors.white,
                          size: 22,
                        ),

                        const SizedBox(height: 5),

                        Text(
                          '$number',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: isLocked ? Colors.black45 : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => loadLevel(currentLevel),
                icon: const Icon(Icons.play_arrow),
                label: Text('PLAY CURRENT LEVEL $currentLevel'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7866DB),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // LETTER BOXES

  Widget letterBoxes(
    String word, {
    Color color = const Color(0xFFE8E5FF),
    Color borderColor = const Color(0xFFB7ACFF),
    bool editable = false,
  }) {
    final int count = startWord.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double tileWidth =
            ((constraints.maxWidth - (count - 1) * 7) / count)
                .clamp(38.0, 62.0)
                .toDouble();

        return SizedBox(
          height: 62,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(count, (index) {
                  final String letter = index < word.length ? word[index] : '';

                  return Container(
                    width: tileWidth,
                    height: 58,
                    margin: const EdgeInsets.symmetric(horizontal: 3.5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: borderColor, width: 1.4),
                    ),
                    child: Text(
                      letter,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF29243D),
                      ),
                    ),
                  );
                }),
              ),

              if (editable)
                Positioned.fill(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    textAlign: TextAlign.center,
                    textCapitalization: TextCapitalization.characters,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.done,
                    maxLength: count,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]')),
                      LengthLimitingTextInputFormatter(count),
                    ],
                    style: const TextStyle(
                      color: Colors.transparent,
                      fontSize: 25,
                    ),
                    cursorColor: Colors.transparent,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      counterText: '',
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (value) {
                      final String upper = value.toUpperCase();

                      if (upper != value) {
                        controller.value = TextEditingValue(
                          text: upper,
                          selection: TextSelection.collapsed(
                            offset: upper.length,
                          ),
                        );
                      }

                      setState(() {});
                    },
                    onSubmitted: (_) => submitWord(),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget arrow() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 7),
      child: Icon(
        Icons.arrow_downward_rounded,
        size: 27,
        color: Color(0xFF77718B),
      ),
    );
  }

  // GAME BOARD

  Widget ladderBoard() {
    return Column(
      children: [
        ...playedWords.asMap().entries.map((entry) {
          final int index = entry.key;
          final String word = entry.value;

          return Column(
            children: [
              if (index > 0) arrow(),

              letterBoxes(
                word,
                color: index == 0
                    ? const Color(0xFFDDF6E9)
                    : const Color(0xFFE8E5FF),
                borderColor: index == 0
                    ? const Color(0xFF80CDA5)
                    : const Color(0xFFAAA0F5),
              ),
            ],
          );
        }),

        if (!completed && !gameOver) ...[
          arrow(),

          letterBoxes(
            controller.text.toUpperCase(),
            color: const Color(0xFFFFF1D6),
            borderColor: const Color(0xFFFFBD59),
            editable: true,
          ),

          const SizedBox(height: 5),

          const Text(
            'TYPE YOUR NEXT WORD',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.3,
              fontWeight: FontWeight.bold,
              color: Color(0xFFB47B22),
            ),
          ),

          arrow(),

          letterBoxes(
            targetWord,
            color: const Color(0xFFFFE2E9),
            borderColor: const Color(0xFFF3A0B3),
          ),
        ],
      ],
    );
  }

  // STATISTICS

  Widget statCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 11, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  // GAME SCREEN

  Widget gameScreen() {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          page = 'levels';
                        });
                      },
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Levels'),
                    ),

                    Text(
                      'LEVEL $selectedLevel',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: Color(0xFF51458E),
                      ),
                    ),

                    Text(
                      '🏆 $totalScore',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8E5FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isReplay
                        ? 'Replay Mode'
                        : selectedLevel < 5
                        ? 'Difficulty: Easy'
                        : selectedLevel < 15
                        ? 'Difficulty: Medium'
                        : 'Difficulty: Hard',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF51458E),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  'Transform $startWord into $targetWord',
                  style: const TextStyle(color: Colors.black54, fontSize: 15),
                ),

                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurple.withOpacity(0.06),
                        blurRadius: 15,
                      ),
                    ],
                  ),
                  child: ladderBoard(),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    statCard(
                      'Moves',
                      '$moves',
                      Icons.swap_vert,
                      Colors.deepPurple,
                    ),
                    statCard(
                      'Mistakes',
                      '$mistakes',
                      Icons.close,
                      Colors.redAccent,
                    ),
                    statCard(
                      'Chances',
                      '$chances',
                      Icons.favorite,
                      Colors.pink,
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: checking || completed || gameOver
                        ? null
                        : submitWord,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7866DB),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: checking
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'SUBMIT WORD',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 8),

                TextButton.icon(
                  onPressed: checking || completed || gameOver
                      ? null
                      : showHint,
                  icon: const Icon(Icons.lightbulb_outline),
                  label: const Text('GET HINT'),
                ),

                if (hintVisible && hintWord != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1D6),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFBD59)),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'YOUR NEXT WORD IS',
                          style: TextStyle(
                            color: Color(0xFFB47B22),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          hintWord!,
                          style: const TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF51458E),
                            letterSpacing: 5,
                          ),
                        ),
                      ],
                    ),
                  ),

                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF51458E),
                  ),
                ),

                if (gameOver) ...[
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    onPressed: restartLevel,
                    icon: const Icon(Icons.refresh),
                    label: const Text('TRY AGAIN'),
                  ),
                ],

                const SizedBox(height: 10),

                TextButton.icon(
                  onPressed: restartLevel,
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('RESTART LEVEL'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // MAIN BUILD

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: page == 'home'
          ? null
          : AppBar(
              backgroundColor: const Color(0xFFF8F7FC),
              elevation: 0,
              title: const Text(
                'Word Ladder 🪜',
                style: TextStyle(
                  color: Color(0xFF37305B),
                  fontWeight: FontWeight.bold,
                ),
              ),
              centerTitle: true,
            ),

      body: page == 'home'
          ? homeScreen()
          : page == 'levels'
          ? levelsScreen()
          : gameScreen(),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    focusNode.dispose();
    super.dispose();
  }
}
