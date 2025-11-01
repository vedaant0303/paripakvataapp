import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/translated_text.dart';

class MusicCategory {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final List<MusicTrack> tracks;
  final Color primaryColor;
  final Color secondaryColor;

  MusicCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.tracks,
    required this.primaryColor,
    required this.secondaryColor,
  });
}

class MusicTrack {
  final String id;
  final String title;
  final String artist;
  final String duration;
  final String?
      audioUrl; // Will be null for demo - would connect to actual audio files
  bool isFavorite;

  MusicTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.duration,
    this.audioUrl,
    this.isFavorite = false,
  });
}

class MusicTherapyData {
  static List<MusicCategory> getCategories() {
    return [
      MusicCategory(
        id: 'sleep',
        name: 'Sleep & Relaxation',
        description: 'Calming sounds to help you fall asleep peacefully',
        icon: Icons.nightlight_round,
        primaryColor: const Color(0xFF9C27B0),
        secondaryColor: const Color(0xFF7B1FA2),
        tracks: [
          MusicTrack(
            id: 'sleep1',
            title: 'Ocean Waves',
            artist: 'Nature Sounds',
            duration: '15:00',
            audioUrl: 'assets/audio/ocean_waves.mp3',
          ),
          MusicTrack(
            id: 'sleep2',
            title: 'Gentle Rain',
            artist: 'Ambient Collection',
            duration: '20:00',
            audioUrl: 'assets/audio/gentle_rain.mp3',
          ),
          MusicTrack(
            id: 'sleep3',
            title: 'Lullaby Dreams',
            artist: 'Sleep Music',
            duration: '12:30',
            audioUrl: 'assets/audio/lullaby_dreams.mp3',
          ),
        ],
      ),
      MusicCategory(
        id: 'stress',
        name: 'Stress Relief',
        description: 'Soothing music to reduce anxiety and tension',
        icon: Icons.spa,
        primaryColor: const Color(0xFF4CAF50),
        secondaryColor: const Color(0xFF388E3C),
        tracks: [
          MusicTrack(
            id: 'stress1',
            title: 'Peaceful Mind',
            artist: 'Meditation Masters',
            duration: '10:00',
            audioUrl: 'assets/audio/peaceful_mind.mp3',
          ),
          MusicTrack(
            id: 'stress2',
            title: 'Zen Garden',
            artist: 'Tranquil Moments',
            duration: '18:00',
            audioUrl: 'assets/audio/zen_garden.mp3',
          ),
          MusicTrack(
            id: 'stress3',
            title: 'Deep Breath',
            artist: 'Calm Sounds',
            duration: '8:30',
            audioUrl: 'assets/audio/deep_breath.mp3',
          ),
        ],
      ),
      MusicCategory(
        id: 'focus',
        name: 'Focus & Concentration',
        description: 'Background music to enhance productivity',
        icon: Icons.psychology,
        primaryColor: const Color(0xFF2196F3),
        secondaryColor: const Color(0xFF1976D2),
        tracks: [
          MusicTrack(
            id: 'focus1',
            title: 'Study Ambience',
            artist: 'Productivity Sounds',
            duration: '30:00',
            audioUrl: 'assets/audio/study_ambience.mp3',
          ),
          MusicTrack(
            id: 'focus2',
            title: 'White Noise',
            artist: 'Focus Collection',
            duration: '25:00',
            audioUrl: 'assets/audio/white_noise.mp3',
          ),
          MusicTrack(
            id: 'focus3',
            title: 'Binaural Beats',
            artist: 'Brain Waves',
            duration: '15:00',
            audioUrl: 'assets/audio/binaural_beats.mp3',
          ),
        ],
      ),
      MusicCategory(
        id: 'nature',
        name: 'Nature Sounds',
        description: 'Pure sounds from nature for relaxation',
        icon: Icons.nature_people,
        primaryColor: const Color(0xFF009688),
        secondaryColor: const Color(0xFF00796B),
        tracks: [
          MusicTrack(
            id: 'nature1',
            title: 'Forest Birds',
            artist: 'Natural Harmony',
            duration: '22:00',
            audioUrl: 'assets/audio/forest_birds.mp3',
          ),
          MusicTrack(
            id: 'nature2',
            title: 'Waterfall',
            artist: 'Nature Symphony',
            duration: '18:00',
            audioUrl: 'assets/audio/waterfall.mp3',
          ),
          MusicTrack(
            id: 'nature3',
            title: 'Campfire Crackle',
            artist: 'Outdoor Sounds',
            duration: '20:00',
            audioUrl: 'assets/audio/campfire_crackle.mp3',
          ),
        ],
      ),
    ];
  }
}

class MusicTherapyScreen extends StatefulWidget {
  const MusicTherapyScreen({super.key});

  @override
  State<MusicTherapyScreen> createState() => _MusicTherapyScreenState();
}

class _MusicTherapyScreenState extends State<MusicTherapyScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  MusicTrack? _currentTrack;
  bool _isPlaying = false;
  bool _isLoading = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  double _volume = 0.7;
  bool _isLooping = false;

  @override
  void initState() {
    super.initState();
    _setupAudioPlayer();
  }

  void _setupAudioPlayer() {
    _audioPlayer.onDurationChanged.listen((duration) {
      if (mounted) {
        setState(() => _duration = duration);
      }
    });

    _audioPlayer.onPositionChanged.listen((position) {
      if (mounted) {
        setState(() => _position = position);
      }
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _position = Duration.zero;
        });
      }
    });

    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });

    // Handle errors
    _audioPlayer.onLog.listen((msg) {
      print('AudioPlayer Log: $msg');
    });
  }

  Future<void> _playTrack(MusicTrack track) async {
    setState(() => _isLoading = true);

    try {
      if (_currentTrack?.id == track.id && _isPlaying) {
        await _audioPlayer.pause();
        setState(() => _isPlaying = false);
      } else {
        // Stop any currently playing audio first
        await _audioPlayer.stop();

        // Play audio from URL
        setState(() {
          _currentTrack = track;
        });

        // Play the audio file from URL or asset
        if (track.audioUrl != null && track.audioUrl!.isNotEmpty) {
          print('Attempting to play: ${track.audioUrl}');

          await _audioPlayer.setReleaseMode(ReleaseMode.stop);
          await _audioPlayer.setVolume(_volume);

          // Check if it's an asset file or URL
          if (track.audioUrl!.startsWith('assets/')) {
            // Play from local asset
            await _audioPlayer.play(
              AssetSource(track.audioUrl!.replaceFirst('assets/', '')),
              volume: _volume,
            );
          } else {
            // Play from URL
            await _audioPlayer.play(
              UrlSource(track.audioUrl!),
              volume: _volume,
            );
          }

          setState(() => _isPlaying = true);
          print('Audio playback started successfully');
        } else {
          throw Exception('No audio URL available');
        }
      }
    } catch (e) {
      print('Audio playback error: $e');
      print('Track details: ${track.title}, URL: ${track.audioUrl}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Unable to play "${track.title}". ${e.toString().contains('PlatformException') ? 'Network error or file not found.' : 'The audio file may be unavailable.'}'),
            backgroundColor: Colors.red.shade700,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
      setState(() {
        _isPlaying = false;
        _currentTrack = null;
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pausePlayback() async {
    await _audioPlayer.pause();
    setState(() => _isPlaying = false);
  }

  Future<void> _resumePlayback() async {
    await _audioPlayer.resume();
    setState(() => _isPlaying = true);
  }

  Future<void> _stopPlayback() async {
    await _audioPlayer.stop();
    setState(() {
      _isPlaying = false;
      _position = Duration.zero;
      _currentTrack = null;
    });
  }

  Future<void> _seekTo(Duration position) async {
    await _audioPlayer.seek(position);
  }

  Future<void> _setVolume(double volume) async {
    await _audioPlayer.setVolume(volume);
    setState(() => _volume = volume);
  }

  void _toggleLoop() {
    setState(() => _isLooping = !_isLooping);
    _audioPlayer
        .setReleaseMode(_isLooping ? ReleaseMode.loop : ReleaseMode.release);
  }

  void _toggleFavorite(MusicTrack track) {
    setState(() => track.isFavorite = !track.isFavorite);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          track.isFavorite ? 'Added to favorites' : 'Removed from favorites',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = MusicTherapyData.getCategories();

    return Scaffold(
      body: Column(
        children: [
          const CustomAppBar(customTitle: 'Music Therapy'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Header
                _buildHeader(),
                const SizedBox(height: 24),

                // Current Playing Card
                if (_currentTrack != null) ...[
                  _buildNowPlayingCard(),
                  const SizedBox(height: 24),
                ],

                // Categories
                ...categories
                    .map((category) => _buildCategorySection(category)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE1BEE7), Color(0xFFBA68C8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child:
                    const Icon(Icons.music_note, color: Colors.white, size: 32),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Music Therapy',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Healing through sound',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Discover calming music and nature sounds to reduce stress, improve sleep, and enhance well-being.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNowPlayingCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.deepPurple.shade800,
            Colors.deepPurple.shade600,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Track Info
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child:
                    const Icon(Icons.music_note, color: Colors.white, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentTrack!.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _currentTrack!.artist,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _toggleFavorite(_currentTrack!),
                icon: Icon(
                  _currentTrack!.isFavorite
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: _currentTrack!.isFavorite ? Colors.red : Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Progress Bar
          Column(
            children: [
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 6),
                  overlayShape:
                      const RoundSliderOverlayShape(overlayRadius: 14),
                ),
                child: Slider(
                  value: _position.inSeconds.toDouble(),
                  max: _duration.inSeconds.toDouble() > 0
                      ? _duration.inSeconds.toDouble()
                      : 100.0,
                  activeColor: Colors.white,
                  inactiveColor: Colors.white.withValues(alpha: 0.3),
                  onChanged: (value) =>
                      _seekTo(Duration(seconds: value.toInt())),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(_position),
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    Text(
                      _currentTrack!.duration,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Playback Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Loop Button
              IconButton(
                onPressed: _toggleLoop,
                icon: Icon(
                  Icons.repeat,
                  color: _isLooping ? Colors.white : Colors.white54,
                ),
              ),
              const SizedBox(width: 20),

              // Previous Button (disabled for demo)
              IconButton(
                onPressed: null,
                icon: const Icon(Icons.skip_previous, color: Colors.white54),
                iconSize: 32,
              ),
              const SizedBox(width: 12),

              // Play/Pause Button
              _isLoading
                  ? const SizedBox(
                      width: 56,
                      height: 56,
                      child: Center(child: CustomLoadingIndicator(size: 24)),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.3),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: IconButton(
                        onPressed:
                            _isPlaying ? _pausePlayback : _resumePlayback,
                        icon: Icon(
                          _isPlaying ? Icons.pause : Icons.play_arrow,
                          color: Colors.deepPurple,
                        ),
                        iconSize: 32,
                        padding: const EdgeInsets.all(12),
                      ),
                    ),
              const SizedBox(width: 12),

              // Next Button (disabled for demo)
              IconButton(
                onPressed: null,
                icon: const Icon(Icons.skip_next, color: Colors.white54),
                iconSize: 32,
              ),
              const SizedBox(width: 20),

              // Stop Button
              IconButton(
                onPressed: _stopPlayback,
                icon: const Icon(Icons.stop, color: Colors.white),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Volume Control
          Row(
            children: [
              const Icon(Icons.volume_down, color: Colors.white70),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 5),
                  ),
                  child: Slider(
                    value: _volume,
                    max: 1.0,
                    activeColor: Colors.white,
                    inactiveColor: Colors.white.withValues(alpha: 0.3),
                    onChanged: _setVolume,
                  ),
                ),
              ),
              const Icon(Icons.volume_up, color: Colors.white70),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(MusicCategory category) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category Header
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [category.primaryColor, category.secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(category.icon, color: Colors.white, size: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      category.description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Track List
        ...category.tracks.map((track) => _buildTrackCard(track, category)),

        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildTrackCard(MusicTrack track, MusicCategory category) {
    final isCurrentTrack = _currentTrack?.id == track.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isCurrentTrack
            ? category.primaryColor.withValues(alpha: 0.1)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrentTrack ? category.primaryColor : Colors.grey.shade200,
          width: isCurrentTrack ? 2 : 1,
        ),
        boxShadow: isCurrentTrack
            ? [
                BoxShadow(
                  color: category.primaryColor.withValues(alpha: 0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [category.primaryColor, category.secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isCurrentTrack && _isPlaying ? Icons.graphic_eq : Icons.music_note,
            color: Colors.white,
            size: 22,
          ),
        ),
        title: Text(
          track.title,
          style: TextStyle(
            fontWeight: isCurrentTrack ? FontWeight.bold : FontWeight.w500,
            color: isCurrentTrack ? category.primaryColor : Colors.black87,
            fontSize: 15,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Row(
          children: [
            Flexible(
              child: Text(
                track.artist,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '• ${track.duration}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () => _toggleFavorite(track),
              icon: Icon(
                track.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: track.isFavorite ? Colors.red : Colors.grey,
                size: 18,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 36,
                minHeight: 36,
              ),
            ),
            IconButton(
              onPressed: () => _playTrack(track),
              icon: Icon(
                isCurrentTrack && _isPlaying
                    ? Icons.pause_circle
                    : Icons.play_circle,
                color: category.primaryColor,
                size: 28,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 36,
                minHeight: 36,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}
