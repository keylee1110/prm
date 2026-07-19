import 'package:flutter/material.dart';

class FormattedChatText extends StatelessWidget {
  const FormattedChatText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final blocks = text.trim().split(RegExp(r'\n\s*\n'));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var blockIndex = 0; blockIndex < blocks.length; blockIndex++) ...[
          if (_isList(blocks[blockIndex]))
            ...blocks[blockIndex].split('\n').map(
                  (line) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('•  '),
                        Expanded(child: _richText(_stripBullet(line))),
                      ],
                    ),
                  ),
                )
          else
            ...blocks[blockIndex].split('\n').map(_richText),
          if (blockIndex != blocks.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }

  bool _isList(String block) {
    final lines = block.split('\n').where((line) => line.trim().isNotEmpty);
    return lines.isNotEmpty &&
        lines.every((line) => RegExp(r'^\s*[-*]\s+').hasMatch(line));
  }

  String _stripBullet(String line) =>
      line.replaceFirst(RegExp(r'^\s*[-*]\s+'), '');

  Widget _richText(String value) {
    final spans = <TextSpan>[];
    var cursor = 0;
    final pattern = RegExp(r'\*\*(.+?)\*\*');
    for (final match in pattern.allMatches(value)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: value.substring(cursor, match.start)));
      }
      spans.add(TextSpan(
        text: match.group(1),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ));
      cursor = match.end;
    }
    if (cursor < value.length) {
      spans.add(TextSpan(text: value.substring(cursor)));
    }
    return Text.rich(
      TextSpan(children: spans.isEmpty ? [TextSpan(text: value)] : spans),
      style: style,
    );
  }
}
