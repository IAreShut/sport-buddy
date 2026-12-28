import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/app_state.dart';
import '../../services/demo_repository.dart';
import '../../theme/sport_buddy_theme.dart';
import '../../widgets/neo_button.dart';
import '../../widgets/sport_icon.dart';

class UploadPhotoSheet extends StatefulWidget {
  const UploadPhotoSheet({super.key, this.initialActivityId});

  final int? initialActivityId;

  @override
  State<UploadPhotoSheet> createState() => _UploadPhotoSheetState();
}

class _UploadPhotoSheetState extends State<UploadPhotoSheet> {
  final _picker = ImagePicker();
  final _captionCtrl = TextEditingController();

  Uint8List? _bytes;
  String _fileName = 'game_photo.jpg';
  int? _activityId;
  String? _error;
  bool _submitting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final activities = context.read<AppState>().activities;
    _activityId ??= widget.initialActivityId ??
        (activities.isNotEmpty ? activities.first.id : null);
  }

  @override
  void dispose() {
    _captionCtrl.dispose();
    super.dispose();
  }

  static const int _maxUploadBytes = 5 * 1024 * 1024;

  bool _isSupportedImage(String name) {
    final lower = name.trim().toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp');
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 82,
      );
      if (picked == null) return;
      if (!_isSupportedImage(picked.name)) {
        if (!mounted) return;
        setState(
          () => _error = 'Only JPG, PNG, or WEBP images are supported.',
        );
        return;
      }
      final data = await picked.readAsBytes();
      if (data.length > _maxUploadBytes) {
        if (!mounted) return;
        setState(
          () => _error = 'Photo is too large. Please pick an image under 5 MB.',
        );
        return;
      }
      if (!mounted) return;
      setState(() {
        _bytes = data;
        _fileName = picked.name;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error = 'Could not read that image. Please choose a JPG, PNG, or WEBP file.',
      );
    }
  }

  Future<void> _submit() async {
    if (_bytes == null) {
      setState(() => _error = 'Please choose a photo first.');
      return;
    }
    final state = context.read<AppState>();
    final activity = state.activities
        .where((a) => a.id == _activityId)
        .firstOrNull;
    if (activity == null) {
      setState(() => _error = 'Select an activity for this photo.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });
    final ok = await state.uploadPhoto(
      activityId: activity.id,
      activityTitle: activity.title,
      sportId: activity.sportId,
      caption: _captionCtrl.text,
      bytes: _bytes!,
      fileName: _fileName,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Photo posted to the community feed!'),
        ),
      );
    } else if (state.errorMessage != null) {
      setState(() => _error = state.errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final maxHeight = MediaQuery.of(context).size.height * 0.9;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: SportBuddyColors.cardOf(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border(
          top: BorderSide(color: SportBuddyColors.lineOf(context), width: 2),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: SportBuddyColors.lineOf(context),
                borderRadius: SportBuddyRadii.pill,
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  24 + MediaQuery.of(context).viewInsets.bottom,
                ),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Upload Game Photo',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            Text(
                              'Share highlights with your squad',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(),
                        style: IconButton.styleFrom(
                          backgroundColor: SportBuddyColors.softOf(context),
                          side: BorderSide(
                            color: SportBuddyColors.lineOf(context),
                            width: 2,
                          ),
                        ),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Semantics(
                    button: true,
                    label: _bytes != null
                        ? 'Change selected game photo'
                        : 'Pick a game photo from gallery',
                    excludeSemantics: true,
                    child: Container(
                      height: 180,
                      decoration: BoxDecoration(
                        color: SportBuddyColors.softOf(context),
                        borderRadius: SportBuddyRadii.card,
                        border: Border.all(
                          color: SportBuddyColors.inkOf(context),
                          width: 2,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _pickImage(ImageSource.gallery),
                          borderRadius: SportBuddyRadii.card,
                          child: Center(
                            child: _bytes != null
                                ? Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.memory(_bytes!, fit: BoxFit.cover),
                                      Positioned(
                                        right: 10,
                                        bottom: 10,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: SportBuddyColors.cardOf(
                                              context,
                                            ),
                                            borderRadius: SportBuddyRadii.pill,
                                            border: Border.all(
                                              color: SportBuddyColors.inkOf(
                                                context,
                                              ),
                                              width: 1.5,
                                            ),
                                          ),
                                          child: Text(
                                            'Tap to change',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.labelSmall,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.add_photo_alternate_outlined,
                                        size: 40,
                                        color: SportBuddyColors.pinkTextOf(
                                          context,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Tap to pick a photo from gallery',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'JPG or PNG',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Select Activity',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<int>(
                    initialValue: state.activities
                            .where((a) => !a.isPending && !a.isRejected)
                            .any((a) => a.id == _activityId)
                        ? _activityId
                        : null,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      hintText: 'Choose an activity',
                    ),
                    items: state.activities
                        .where((a) => !a.isPending && !a.isRejected)
                        .map((a) {
                      final sport = state.sportById(a.sportId);
                      return DropdownMenuItem(
                        value: a.id,
                        child: Row(
                          children: [
                            SportIcon(
                              slug: sport?.slug,
                              size: 16,
                              color: SportBuddyColors.inkOf(context),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                a.title,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (v) => setState(() => _activityId = v),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Caption',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _captionCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Great rally at Shah Alam Court 3!',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: SportBuddyColors.infoBgOf(context),
                      borderRadius: SportBuddyRadii.row,
                      border: Border.all(
                        color: SportBuddyColors.infoLineOf(context),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: SportBuddyColors.infoInkOf(context),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            !state.isLive &&
                                    _bytes != null &&
                                    _bytes!.length >
                                        DemoRepository.maxPersistedPhotoBytes
                                ? 'Photos publish directly to the community feed. In Demo Mode, images over 200 KB are kept for this session only.'
                                : 'Photos publish directly to the community feed. Admins can remove inappropriate posts.',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  height: 1.35,
                                  color: SportBuddyColors.infoInkOf(context),
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _error!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  NeoButton(
                    label: 'Submit Photo',
                    icon: Icons.cloud_upload_outlined,
                    fullWidth: true,
                    loading: _submitting,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
