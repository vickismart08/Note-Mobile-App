class Note {
  final String title;
  String content;

  Note({
    required this.title,
    required this.content,
  });

  Map<String, dynamic> toJson() {
    return {'title': title, 'content': content};
  }

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      title: json['title'] as String,
      content: json['content'] as String,
    );
  }
  


  static String extractTitle(String content) {
    if (content.trim().isEmpty) {
      return 'Untitled';
    }
    String trimmed = content.trim();
    List<String> words = trimmed.split(RegExp(r'\s+'));
    return words.isNotEmpty ? words.first.substring(0, words.first.length.clamp(0, 50)) : 'Untitled';
  }

}