import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const BirdleApp());
}

class BirdleApp extends StatelessWidget {
  const BirdleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Birdle',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F8F8),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4CAF50)),
        fontFamily: 'Roboto',
      ),
      home: const BirdlePage(),
    );
  }
}

enum TileState { empty, absent, present, correct }

class GuessTile {
  const GuessTile(this.letter, this.state);

  final String letter;
  final TileState state;
}

class BirdlePage extends StatefulWidget {
  const BirdlePage({super.key});

  @override
  State<BirdlePage> createState() => _BirdlePageState();
}

class _BirdlePageState extends State<BirdlePage> {
  static const int wordLength = 5;
  static const int maxGuesses = 5;
  static const String answer = 'CRANE';

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final List<List<GuessTile>> _guesses = [
    _scoreGuess('STARE'),
    _scoreGuess('TRACE'),
  ];

  String _currentGuess = '';
  String _message = '';
  bool _gameOver = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  static List<GuessTile> _scoreGuess(String guess) {
    final answerLetters = answer.split('');
    final guessLetters = guess.toUpperCase().split('');
    final states = List<TileState>.filled(wordLength, TileState.absent);

    for (var i = 0; i < wordLength; i++) {
      if (guessLetters[i] == answerLetters[i]) {
        states[i] = TileState.correct;
        answerLetters[i] = '';
      }
    }

    for (var i = 0; i < wordLength; i++) {
      if (states[i] == TileState.correct) {
        continue;
      }

      final matchIndex = answerLetters.indexOf(guessLetters[i]);
      if (matchIndex != -1) {
        states[i] = TileState.present;
        answerLetters[matchIndex] = '';
      }
    }

    return [
      for (var i = 0; i < wordLength; i++)
        GuessTile(guessLetters[i], states[i]),
    ];
  }

  void _submitGuess() {
    if (_gameOver) {
      _resetGame();
      return;
    }

    final guess = _currentGuess.toUpperCase();
    if (guess.length != wordLength) {
      setState(() => _message = 'Enter a 5-letter bird word.');
      _focusNode.requestFocus();
      return;
    }

    setState(() {
      _guesses.add(_scoreGuess(guess));
      _controller.clear();
      _currentGuess = '';

      if (guess == answer) {
        _message = 'You got it!';
        _gameOver = true;
      } else if (_guesses.length == maxGuesses) {
        _message = 'The word was $answer.';
        _gameOver = true;
      } else {
        _message = '';
      }
    });

    _focusNode.requestFocus();
  }

  void _resetGame() {
    setState(() {
      _guesses
        ..clear()
        ..addAll([_scoreGuess('STARE'), _scoreGuess('TRACE')]);
      _controller.clear();
      _currentGuess = '';
      _message = '';
      _gameOver = false;
    });
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Birdle',
                    style: TextStyle(
                      color: Color(0xFF1B2224),
                      fontSize: 36,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: 28),
                  BirdleBoard(
                    guesses: _guesses,
                    currentGuess: _currentGuess,
                    maxGuesses: maxGuesses,
                    wordLength: wordLength,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          focusNode: _focusNode,
                          enabled: !_gameOver,
                          autofocus: true,
                          textCapitalization: TextCapitalization.characters,
                          textInputAction: TextInputAction.done,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 26,
                            letterSpacing: 8,
                            color: Color(0xFF1B2224),
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            filled: true,
                            fillColor: const Color(0xFFFFF8FF),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 18,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(40),
                              borderSide: const BorderSide(
                                color: Color(0xFF667174),
                                width: 1.6,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(40),
                              borderSide: const BorderSide(
                                color: Color(0xFF667174),
                                width: 1.6,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(40),
                              borderSide: const BorderSide(
                                color: Color(0xFF455154),
                                width: 2,
                              ),
                            ),
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp('[a-zA-Z]'),
                            ),
                            LengthLimitingTextInputFormatter(wordLength),
                          ],
                          maxLength: wordLength,
                          onChanged: (value) {
                            setState(() {
                              _currentGuess = value.toUpperCase();
                              _message = '';
                            });
                          },
                          onSubmitted: (_) => _submitGuess(),
                        ),
                      ),
                      const SizedBox(width: 18),
                      IconButton(
                        tooltip: _gameOver ? 'Play again' : 'Submit guess',
                        onPressed: _submitGuess,
                        icon: Icon(
                          _gameOver
                              ? Icons.replay_circle_filled
                              : Icons.upload_rounded,
                        ),
                        color: const Color(0xFF4C575A),
                        iconSize: 46,
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 88, top: 6),
                      child: Text(
                        '${_currentGuess.length}/$wordLength',
                        style: const TextStyle(
                          color: Color(0xFF3C4548),
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: _message.isEmpty
                        ? const SizedBox(height: 24)
                        : Text(
                            _message,
                            key: ValueKey(_message),
                            style: const TextStyle(
                              color: Color(0xFF3C4548),
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BirdleBoard extends StatelessWidget {
  const BirdleBoard({
    super.key,
    required this.guesses,
    required this.currentGuess,
    required this.maxGuesses,
    required this.wordLength,
  });

  final List<List<GuessTile>> guesses;
  final String currentGuess;
  final int maxGuesses;
  final int wordLength;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: wordLength / maxGuesses,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: maxGuesses * wordLength,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: wordLength,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemBuilder: (context, index) {
          final row = index ~/ wordLength;
          final column = index % wordLength;

          if (row < guesses.length) {
            final tile = guesses[row][column];
            return BirdleTile(letter: tile.letter, state: tile.state);
          }

          if (row == guesses.length && column < currentGuess.length) {
            return BirdleTile(
              letter: currentGuess[column],
              state: TileState.empty,
              isActive: true,
            );
          }

          return const BirdleTile(letter: '', state: TileState.empty);
        },
      ),
    );
  }
}

class BirdleTile extends StatelessWidget {
  const BirdleTile({
    super.key,
    required this.letter,
    required this.state,
    this.isActive = false,
  });

  final String letter;
  final TileState state;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      TileState.correct => const Color(0xFF4CAF50),
      TileState.present => const Color(0xFFFFEB3B),
      TileState.absent => const Color(0xFFA4A4A4),
      TileState.empty => Colors.white,
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        border: Border.all(
          color: isActive ? const Color(0xFF7E8B8E) : const Color(0xFFD7D7D7),
          width: isActive ? 2 : 1.5,
        ),
      ),
      child: Center(
        child: Text(
          letter,
          style: const TextStyle(
            color: Color(0xFF171C1E),
            fontSize: 32,
            fontWeight: FontWeight.w400,
            letterSpacing: 0,
          ),
        ),
      ),
    );
  }
}
