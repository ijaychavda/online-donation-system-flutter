class FaqItem {
  final String id;
  final String question;
  final String answer;
  final int order;

  const FaqItem({
    required this.id,
    required this.question,
    required this.answer,
    required this.order,
  });

  factory FaqItem.fromJson(Map<String, dynamic> json) {
    return FaqItem(
      id: json['id'] as String,
      question: json['question'] as String? ?? '',
      answer: json['answer'] as String? ?? '',
      order: (json['order'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'answer': answer,
      'order': order,
    };
  }
}
