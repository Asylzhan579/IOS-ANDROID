const scale = [
  (95, 'A', 4.0),
  (90, 'A-', 3.67),
  (85, 'B+', 3.33),
  (80, 'B', 3.0),
  (75, 'B-', 2.67),
  (70, 'C+', 2.33),
  (65, 'C', 2.0),
  (60, 'C-', 1.67),
  (55, 'D+', 1.33),
  (50, 'D', 1.0),
  (25, 'FX', 0.5),
  (0, 'F', 0.0),
];

class Subject {
  final String title;
  final int credits, score, semester;
  final bool favorite;
  const Subject(
    this.title,
    this.credits,
    this.score,
    this.semester, {
    this.favorite = false,
  });
  static (int, String, double) grade(int score) =>
      scale.firstWhere((item) => score >= item.$1);
  String get letter => grade(score).$2;
  double get points => grade(score).$3;
  Map<String, dynamic> toJson() => {
    'title': title,
    'credits': credits,
    'score': score,
    'semester': semester,
    'favorite': favorite,
  };
  factory Subject.fromJson(Map<String, dynamic> json) => Subject(
    json['title'] as String,
    json['credits'] as int,
    json['score'] as int,
    json['semester'] as int,
    favorite: json['favorite'] == true,
  );
}

int creditsOf(List<Subject> list) => list.fold(0, (sum, s) => sum + s.credits);
double pointsOf(List<Subject> list) =>
    list.fold(0.0, (sum, s) => sum + s.points * s.credits);
double gpaOf(List<Subject> list) =>
    list.isEmpty ? 0 : pointsOf(list) / creditsOf(list);
double requiredGpa(List<Subject> list, double target, int left) =>
    (target * (creditsOf(list) + left) - pointsOf(list)) / left;
