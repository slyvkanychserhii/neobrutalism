import 'package:flutter/widgets.dart';
import 'package:neobrutalism/neobrutalism.dart';
import 'package:neobrutalism_example/widgets/section.dart';

/// NeoDialog, NeoBottomSheet and NeoToast.
class OverlaysPage extends StatefulWidget {
  const OverlaysPage({super.key});

  @override
  State<OverlaysPage> createState() => _OverlaysPageState();
}

class _OverlaysPageState extends State<OverlaysPage> {
  static const _rule =
      'A rule of the service, long enough to wrap onto another line.';

  String _result = 'Nothing yet';

  void _show(Object? result) =>
      setState(() => _result = result?.toString() ?? 'Dismissed');

  Future<void> _confirm() async {
    final deleted = await showNeoDialog<bool>(
      context: context,
      builder: (context) => NeoDialog(
        icon: const Icon(NeoIcons.delete),
        title: const Text('Delete the file?'),
        content: const Text(
          'The file goes for good: it cannot be brought back.',
        ),
        semanticLabel: 'Delete the file?',
        actions: [
          NeoButton.secondary(
            label: 'Cancel',
            onPressed: () => Navigator.pop(context, false),
          ),
          NeoButton.danger(
            label: 'Delete',
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    _show(deleted == null ? null : (deleted ? 'Deleted' : 'Cancelled'));
  }

  Future<void> _terms() async {
    final agreed = await showNeoDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => NeoDialog(
        title: const Text('Terms of use'),
        content: Text(
          [for (var i = 1; i <= 30; i++) '$i. $_rule'].join('\n\n'),
        ),
        actions: [
          NeoButton(
            label: 'I agree',
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    _show(agreed == true ? 'Agreed' : null);
  }

  Future<void> _share() async {
    final picked = await showNeoBottomSheet<String>(
      context: context,
      builder: (context) => NeoBottomSheet(
        semanticLabel: 'Share',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Share', style: context.neo.typography.title),
            SizedBox(height: context.neo.spacing.sm),
            for (final (icon, label) in [
              (NeoIcons.link, 'Copy link'),
              (NeoIcons.mail, 'Send by email'),
              (NeoIcons.download, 'Download'),
            ]) ...[
              NeoButton.secondary(
                label: label,
                icon: Icon(icon),
                onPressed: () => Navigator.pop(context, label),
              ),
              SizedBox(height: context.neo.spacing.sm),
            ],
          ],
        ),
      ),
    );
    _show(picked);
  }

  Future<void> _comment() async {
    final text = await showNeoBottomSheet<String>(
      context: context,
      builder: (context) => const NeoBottomSheet(child: _CommentForm()),
    );
    _show(text == null ? null : 'Comment: $text');
  }

  Future<void> _list() async {
    final city = await showNeoBottomSheet<String>(
      context: context,
      builder: (context) => NeoBottomSheet(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (var i = 1; i <= 40; i++)
              Padding(
                padding: EdgeInsets.only(bottom: context.neo.spacing.xs),
                child: NeoButton.secondary(
                  label: 'City $i',
                  onPressed: () => Navigator.pop(context, 'City $i'),
                ),
              ),
          ],
        ),
      ),
    );
    _show(city);
  }

  void _toast(NeoToastKind kind, String message, {bool undo = false}) {
    showNeoToast(
      context,
      message: message,
      kind: kind,
      actionLabel: undo ? 'Undo' : null,
      onAction: undo ? () => _show('Undone') : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final s = neo.spacing;
    Widget row(List<Widget> children) =>
        Wrap(spacing: s.md, runSpacing: s.md, children: children);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Result: $_result',
          style: neo.typography.bodyStrong.copyWith(
            color: neo.colors.onBackground,
          ),
        ),
        SizedBox(height: s.lg),
        GallerySection(
          'Dialogs',
          child: row([
            NeoButton(label: 'Confirm', onPressed: _confirm),
            NeoButton.secondary(label: 'Long, must agree', onPressed: _terms),
          ]),
        ),
        GallerySection(
          'Bottom sheets',
          child: row([
            NeoButton(label: 'Share', onPressed: _share),
            NeoButton.secondary(label: 'With a field', onPressed: _comment),
            NeoButton.secondary(label: 'Long list', onPressed: _list),
          ]),
        ),
        GallerySection(
          'Toasts',
          child: row([
            NeoButton.secondary(
              label: 'Info',
              onPressed: () => _toast(NeoToastKind.info, 'Settings saved'),
            ),
            NeoButton.secondary(
              label: 'Success',
              onPressed: () => _toast(NeoToastKind.success, 'Photo uploaded'),
            ),
            NeoButton.secondary(
              label: 'Warning',
              onPressed: () => _toast(NeoToastKind.warning, 'Battery low'),
            ),
            NeoButton.danger(
              label: 'Delete',
              onPressed: () =>
                  _toast(NeoToastKind.danger, 'Message deleted', undo: true),
            ),
          ]),
        ),
      ],
    );
  }
}

class _CommentForm extends StatefulWidget {
  const _CommentForm();

  @override
  State<_CommentForm> createState() => _CommentFormState();
}

class _CommentFormState extends State<_CommentForm> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.neo.spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NeoTextField(
          label: 'Comment',
          hint: 'Say something',
          controller: _text,
          autofocus: true,
        ),
        SizedBox(height: s.md),
        NeoButton(
          label: 'Send',
          onPressed: () => Navigator.pop(context, _text.text),
        ),
      ],
    );
  }
}
