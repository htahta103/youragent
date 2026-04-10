import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Audio recording button.
///
/// Currently shows a placeholder — the `record` package has a known
/// cross-platform compilation issue (record_linux vs record_platform_interface).
/// Audio recording will be wired once the upstream fix lands.
/// The translation provider + service layer already support audio translation.
class AudioInputButton extends StatelessWidget {
  const AudioInputButton({
    super.key,
    required this.enabled,
    required this.onAudioRecorded,
  });

  final bool enabled;
  final void Function(String path) onAudioRecorded;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Audio translation (coming soon)',
      child: IconButton(
        onPressed: enabled
            ? () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Audio recording requires a compatible recording plugin. Coming soon!',
                    ),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            : null,
        icon: const Icon(Icons.mic_rounded),
        color: AppColors.textSecondary,
      ),
    );
  }
}
