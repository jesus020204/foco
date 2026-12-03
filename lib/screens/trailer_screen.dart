import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

/// Pantalla de reproducción en línea para el tráiler oficial de YouTube.
class TrailerScreen extends StatefulWidget {
  const TrailerScreen({super.key});

  @override
  State<TrailerScreen> createState() => _TrailerScreenState();
}

class _TrailerScreenState extends State<TrailerScreen> {
  YoutubePlayerController? _controller;
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInitialized) return;

    // Lee el videoId desde los argumentos de la ruta una sola vez al montar el contexto.
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String && args.trim().isNotEmpty) {
      _controller = YoutubePlayerController.fromVideoId(
        videoId: args.trim(),
        autoPlay: true,
        params: const YoutubePlayerParams(
          mute: false,
          enableCaption: true,
          showControls: true,
          showFullscreenButton: true,
        ),
      );
    }

    _isInitialized = true;
  }

  @override
  void dispose() {
    _controller?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Tráiler'),
      ),
      body: _buildBody(),
    );
  }

  /// Muestra el reproductor en proporción 16:9 o un mensaje de respaldo si no hay videoId.
  Widget _buildBody() {
    if (_controller == null) {
      return const Center(
        child: Text(
          'No se encontró un tráiler disponible.',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return Center(
      child: YoutubePlayer(controller: _controller!, aspectRatio: 16 / 9),
    );
  }
}
