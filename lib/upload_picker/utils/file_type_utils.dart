import 'package:flutter/material.dart';

/// Matches the team's type strings: 'image', 'docs', 'folder', 'file'.
String typeFromName(String name) {
  final dot = name.lastIndexOf('.');
  final ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  switch (ext) {
    case 'jpg':
    case 'jpeg':
    case 'png':
    case 'gif':
    case 'webp':
      return 'image';
    case 'doc':
    case 'docx':
    case 'ppt':
    case 'pptx':
    case 'xls':
    case 'xlsx':
    case 'txt':
      return 'docs';
    default:
      return 'file';
  }
}

IconData iconForType(String type) {
  switch (type) {
    case 'image':
      return Icons.image_outlined;
    case 'docs':
      return Icons.description_outlined;
    case 'folder':
      return Icons.folder_outlined;
    default:
      return Icons.insert_drive_file_outlined;
  }
}
