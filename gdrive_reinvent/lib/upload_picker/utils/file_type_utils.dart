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
    case 'mp4':
      return 'video';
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

String extensionForType(String type) {
  switch (type) {
    case 'image':
      return 'png';
    case 'video':
      return 'mp4';
    case 'file':
      return 'pdf';
    default:
      return 'txt';
  }
}
