import 'package:flutter/material.dart';

class InlineNotice extends StatelessWidget {
  const InlineNotice({required this.icon, required this.message, super.key});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1C9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF725800)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF594600),
                      height: 1.35,
                    )),
          ),
        ],
      ),
    );
  }
}

class RegisterBadge extends StatelessWidget {
  const RegisterBadge({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final restricted = label.toLowerCase().contains('friend');
    final background = restricted ? const Color(0xFFFFE5D8) : const Color(0xFFE9ECFF);
    final foreground = restricted ? const Color(0xFF963D17) : const Color(0xFF3C4EB1);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              )),
    );
  }
}

class SpeakButton extends StatelessWidget {
  const SpeakButton({required this.onPressed, this.label = 'Play pronunciation', super.key});

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: label,
      onPressed: onPressed,
      icon: const Icon(Icons.volume_up_rounded),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(text.toUpperCase(),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              )),
    );
  }
}
