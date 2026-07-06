const videoExtensions = {
  '.mp4',
  '.mkv',
  '.avi',
  '.mov',
  '.m4v',
  '.ts',
  '.webm',
  '.flv',
  '.wmv',
};

bool isVideoFile(String name) {
  final dot = name.lastIndexOf('.');
  if (dot < 0) return false;
  return videoExtensions.contains(name.substring(dot).toLowerCase());
}
