import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/camera_service.dart';
import '../providers/deck_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_page.dart';

enum _InputMode { text, image }

class GeneratorScreen extends StatefulWidget {
  const GeneratorScreen({super.key});

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  final _titleController = TextEditingController();
  final _sourceController = TextEditingController();
  final _titleFocus = FocusNode();
  _InputMode _inputMode = _InputMode.text;
  StudyPhoto? _photo;
  bool _picking = false;
  String? _generationError;
  bool get _busy => _picking || context.read<DeckProvider>().generating;
  bool _allowLeave = false;
  bool _checkingLeave = false;
  String? _titleError;
  String? _sourceError;

  bool get _hasInput =>
      _titleController.text.isNotEmpty ||
      _sourceController.text.isNotEmpty ||
      _photo != null;

  @override
  void initState() {
    super.initState();
    _pickPhoto();
  }

  Future<void> _pickPhoto([ImageSource? source]) async {
    if (_picking) return;
    setState(() => _picking = true);
    final camera = context.read<CameraService>();
    try {
      final photo =
          source == null ? await camera.recover() : await camera.pick(source);
      if (photo != null && mounted) {
        setState(() {
          _photo = photo;
          _inputMode = _InputMode.image;
          _sourceError = null;
          _generationError = null;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _inputMode = _InputMode.image;
          _sourceError = error is PhotoException
              ? error.message
              : 'Could not open the photo. Try the gallery or enter your notes.';
        });
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _sourceController.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  String? _validateTitle(String value) {
    if (value.trim().isEmpty) return 'Enter a deck title.';
    return null;
  }

  Future<void> _generate() async {
    if (_busy) return;
    setState(() {
      _generationError = null;
      _titleError = null;
      _sourceError = null;
    });
    final error = _validateTitle(_titleController.text);
    if (error != null) {
      setState(() => _titleError = error);
      _titleFocus.requestFocus();
      return;
    }

    if (_inputMode == _InputMode.text &&
        _sourceController.text.trim().isEmpty) {
      setState(() => _sourceError = 'Enter a topic or some notes first.');
      return;
    }
    if (_inputMode == _InputMode.image && _photo == null) {
      setState(() => _sourceError = 'Take or choose a photo first.');
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    final provider = context.read<DeckProvider>();
    final success = await provider.generate(
        title: _titleController.text,
        text: _inputMode == _InputMode.text
            ? _sourceController.text.trim()
            : null,
        photo: _inputMode == _InputMode.image ? _photo : null);
    if (!mounted) return;
    if (!success) {
      setState(() => _generationError = provider.generationError);
      return;
    }
    setState(() => _allowLeave = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(const SnackBar(content: Text('Deck saved')));
    });
  }

  Future<void> _leave() async {
    if (_checkingLeave || _busy) return;
    _checkingLeave = true;
    var leave = !_hasInput;
    if (!leave) {
      leave = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('Discard this draft?'),
              content: const Text(
                  'The title and notes you entered have not been saved.'),
              actions: [
                TextButton(
                    autofocus: true,
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('Keep editing')),
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: const Text('Discard draft')),
              ],
            ),
          ) ??
          false;
    }
    if (!mounted) return;
    _checkingLeave = false;
    if (!leave) return;
    setState(() => _allowLeave = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final generating = context.watch<DeckProvider>().generating;
    return PopScope(
      canPop: _allowLeave || (!_hasInput && !_busy),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
            title: const Text('Create a deck'),
            leading: BackButton(onPressed: _leave)),
        body: AppPage(children: [
          TextField(
            key: const ValueKey('deck-title'),
            controller: _titleController,
            focusNode: _titleFocus,
            maxLength: 60,
            enabled: !_busy,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
                labelText: 'Deck title',
                hintText: 'For example, Flutter basics',
                errorText: _titleError),
            onChanged: (_) => setState(() {
              _titleError = null;
            }),
          ),
          const SizedBox(height: 12),
          SegmentedButton<_InputMode>(
            segments: const [
              ButtonSegment(
                  value: _InputMode.text,
                  label: Text('Text'),
                  icon: Icon(Icons.notes)),
              ButtonSegment(
                  value: _InputMode.image,
                  label: Text('Image'),
                  icon: Icon(Icons.image_outlined)),
            ],
            selected: {_inputMode},
            onSelectionChanged: _busy
                ? null
                : (selection) => setState(() {
                      _inputMode = selection.first;
                      _sourceError = null;
                    }),
          ),
          const SizedBox(height: 20),
          if (_inputMode == _InputMode.text)
            TextField(
              key: const ValueKey('source-text'),
              controller: _sourceController,
              enabled: !_busy,
              minLines: 4,
              maxLines: 7,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                  labelText: 'Topic or notes',
                  hintText: 'What would you like to practise?',
                  alignLabelWithHint: true,
                  errorText: _sourceError),
              onChanged: (_) => setState(() => _sourceError = null),
            )
          else ...[
            Wrap(spacing: 12, runSpacing: 12, children: [
              OutlinedButton.icon(
                  onPressed:
                      _busy ? null : () => _pickPhoto(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Camera')),
              OutlinedButton.icon(
                  onPressed:
                      _busy ? null : () => _pickPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Gallery')),
            ]),
            if (_photo != null) ...[
              const SizedBox(height: 16),
              Image.memory(_photo!.bytes,
                  height: 220,
                  fit: BoxFit.contain,
                  semanticLabel: 'Selected study photo',
                  errorBuilder: (_, __, ___) => const Text(
                      'Unable to preview this image. Choose a different photo.')),
              TextButton(
                  onPressed: _busy ? null : () => setState(() => _photo = null),
                  child: const Text('Remove photo')),
            ],
            if (_sourceError != null)
              Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_sourceError!,
                      style: const TextStyle(color: AppColors.danger))),
          ],
          const SizedBox(height: 20),
          const Text(
              'Generate 5–10 cards by sending your selected notes or photo to OpenAI. Saved decks work offline.',
              style: TextStyle(
                  fontSize: 12, height: 1.45, color: AppColors.muted)),
          const SizedBox(height: 20),
          if (_generationError != null)
            Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(_generationError!,
                    style: const TextStyle(color: AppColors.danger))),
          FilledButton.icon(
            onPressed: _busy ? null : _generate,
            icon: generating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.auto_awesome_outlined),
            label: Text(generating ? 'Generating…' : 'Generate cards'),
          ),
        ]),
      ),
    );
  }
}
