
class Course {
  final String name;
  final int creditUnit;
  final String grade;

  const Course({
    required this.name,
    required this.creditUnit,
    required this.grade,
  });

  // Convert a letter grade to its grade point.
  double get gradePoint {
    switch (grade) {
      case 'A':
        return 5;
      case 'B':
        return 4;
      case 'C':
        return 3;
      case 'D':
        return 2;
      case 'E':
        return 1;
      case 'F':
        return 0;
      default:
        return 0;
    }
  }

  // Calculate the quality points for this course.
  double get qualityPoint => creditUnit * gradePoint;
}
