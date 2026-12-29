import 'dart:async';

import 'package:flutter/services.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:vibez/core/core_app.dart';

import 'widgets/search_widgets.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _speech = stt.SpeechToText();
  String _debouncedQuery = '';
  bool _isListening = false;
  Timer? _debounce;

  void _onChanged(String val) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      if (mounted) setState(() => _debouncedQuery = val.trim());
    });
  }

  Future<void> _toggleMic() async {
    HapticFeedback.lightImpact();
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      return;
    }
    final ok = await _speech.initialize();
    if (ok) {
      setState(() => _isListening = true);
      await _speech.listen(
        onResult: (res) {
          if (res.recognizedWords.isNotEmpty) {
            _controller.text = res.recognizedWords;
            if (res.finalResult) {
              setState(() {
                _isListening = false;
                _debouncedQuery = res.recognizedWords.trim();
              });
            }
          }
        },
      );
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _speech.stop();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tracksAsync = ref.watch(searchTracksProvider(_debouncedQuery));
    final artistsAsync = ref.watch(searchArtistsProvider(_debouncedQuery));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppBackground(
        glowAlignment: const Alignment(0.5, -0.92),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              SearchInputBarWidget(
                controller: _controller,
                query: _debouncedQuery,
                isListening: _isListening,
                onChanged: _onChanged,
                onClear: () {
                  _controller.clear();
                  setState(() => _debouncedQuery = '');
                },
                onMicTap: _toggleMic,
              ),
              Expanded(
                child: _debouncedQuery.isEmpty
                    ? SearchRecommendedGrid(
                        onCategoryTap: (q) {
                          _controller.text = q;
                          setState(() => _debouncedQuery = q);
                        },
                      )
                    : tracksAsync.when(
                        loading: () => const SingleChildScrollView(
                          child: TracksShimmerList(
                            showArtistCircles: true,
                            itemCount: 6,
                          ),
                        ),
                        error: (e, _) => Center(
                          child: AnimatedEmptyTracks(
                            title: 'Search Failed',
                            subtitle: e.toString(),
                          ),
                        ),
                        data: (tracks) => SearchResultsListWidget(
                          tracks: tracks,
                          artists: artistsAsync.value ?? [],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
