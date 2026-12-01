import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class DocumentationPage extends StatelessWidget {
  const DocumentationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Documentation & FAQs')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Drive Reinvented', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  'Memories kept safe and accessible for everyone. '
                  'Redesigning Google Drive to be more efficient and convenient for mobile use.',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _DocumentationSection(
            icon: Icons.edit_document,
            title: 'Application overview',
            description:
                'Redesign mobile file browsing, uploading, status feedback, storage/file inspection, and upload/shared item cleanup to make Google Drive more convenient, visible, and resilient on mobile while reducing cognitive load.',
          ),
          const _DocumentationSection(
            icon: Icons.remove_red_eye_outlined,
            title: 'Browse Files',
            description:
                'Navigate across Home for recent files, Shared for shared items, Files for every file uploaded/accessed and Upload page for uploads.',
          ),
          const _DocumentationSection(
            icon: Icons.cloud_upload_outlined,
            title: 'Manage Active and Failed Uploads',
            description:
                'Added the ability to track progress, speed, and status via the Upload page with the ability to cancel, pause, and retry depending on the status of the upload.',
          ),
          const _DocumentationSection(
            icon: Icons.notification_important,
            title: 'Feedback and Alerts',
            description:
                'Added the ability to see visual and optional audio cues during the upload workflow.',
          ),
          const _DocumentationSection(
            icon: Icons.perm_device_information,
            title: 'Upload history',
            description:
                'Added the feature to see overflowed text file names which allows users to know what exact file has been uploaded successfully or failed.',
          ),
          const SizedBox(height: 24),
          Text(
            'Frequently Asked Questions',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          const _FaqItem(
            question: 'Why did an upload fail?',
            answer:
                'Uploads can fail when Wi-Fi is disconnected or there is not '
                'enough storage. Reconnect or free space, then choose Retry.',
          ),
          const _FaqItem(
            question: 'Does deleting upload history delete my files?',
            answer:
                'No. Deleting an entry or all history removes only the upload '
                'record. Completed files remain in Drive.',
          ),
          const _FaqItem(
            question: 'How do I check an upload’s progress?',
            answer:
                'Use the upload queue banner or open Uploads from the menu. '
                'The queue shows each upload’s progress, speed, and status.',
          ),
          const _FaqItem(
            question: 'What does the storage bar show?',
            answer:
                'It shows how much account storage is available and how much '
                'is currently used.',
          ),
          const _FaqItem(
            question: 'Why does the upload complete snackbar not dismiss itself?',
            answer:
                'So that users who step away or leave the app running '
                'can still see that their upload finished when they return. '
                'You can dismiss it manually at any time by tapping the close '
                'button or swiping it away.',
          ),
        ],
      ),
    );
  }
}

class _FaqItem extends StatelessWidget {
  const _FaqItem({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final scheme = AppTheme.lightTheme.colorScheme;
    return Card(
      color: scheme.surfaceContainer,
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        iconColor: scheme.primary,
        collapsedIconColor: scheme.onSurfaceVariant,
        title: Text(question),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(answer)],
      ),
    );
  }
}

class _DocumentationSection extends StatelessWidget {
  const _DocumentationSection({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final scheme = AppTheme.lightTheme.colorScheme;
    return Card(
      color: scheme.surfaceContainer,
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(description),
        isThreeLine: true,
      ),
    );
  }
}