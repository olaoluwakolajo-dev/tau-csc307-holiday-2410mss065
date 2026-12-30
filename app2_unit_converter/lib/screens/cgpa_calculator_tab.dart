
import 'package:material_ui/material_ui.dart';
import '../models/course.dart';

class CgpaCalculatorTab extends StatefulWidget {
  const CgpaCalculatorTab({super.key});

  @override
  State<CgpaCalculatorTab> createState() =>
      _CgpaCalculatorTabState();
}

class _CgpaCalculatorTabState extends State<CgpaCalculatorTab> {
  final TextEditingController _courseController =
  TextEditingController();

  final TextEditingController _unitController =
  TextEditingController();

  String _selectedGrade = 'A';

  final List<Course> _courses = [];

  final Color navy = const Color(0xFF14233B);
  final Color teal = const Color(0xFF16B8A6);
  final Color background = const Color(0xFFF4F6FA);

  double get totalCreditUnits {
    return _courses.fold(
      0,
          (sum, course) => sum + course.creditUnit,
    ).toDouble();
  }

  double get totalQualityPoints {
    return _courses.fold(
      0.0,
          (sum, course) => sum + course.qualityPoint,
    );
  }

  double get gpa {
    if (totalCreditUnits == 0) return 0;
    return totalQualityPoints / totalCreditUnits;
  }

  @override
  void dispose() {
    _courseController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  void _addCourse() {
    final name = _courseController.text.trim();
    final units = int.tryParse(_unitController.text.trim());

    if (name.isEmpty) {
      _showMessage('Please enter a course code or title.');
      return;
    }

    if (units == null || units <= 0) {
      _showMessage('Enter a valid positive credit unit.');
      return;
    }

    setState(() {
      _courses.add(
        Course(
          name: name,
          creditUnit: units,
          grade: _selectedGrade,
        ),
      );

      _courseController.clear();
      _unitController.clear();
      _selectedGrade = 'A';
    });

    FocusScope.of(context).unfocus();

    _showMessage('Course added successfully!');
  }

  void _removeCourse(int index) {
    final removedCourse = _courses[index];

    setState(() {
      _courses.removeAt(index);
    });

    _showMessage('${removedCourse.name} removed.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: navy,
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: navy,
        fontSize: 13,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.8,
      ),
    );
  }

  InputDecoration _inputDecoration(
      String label,
      IconData icon,
      ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: teal),
      filled: true,
      fillColor: background,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _buildCourseCard(Course course, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE8ECF2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: teal.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                course.grade,
                style: TextStyle(
                  color: navy,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.name,
                  style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${course.creditUnit} credit unit'
                      '${course.creditUnit == 1 ? '' : 's'}'
                      '  •  ${course.gradePoint} grade points',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                course.qualityPoint.toStringAsFixed(1),
                style: TextStyle(
                  color: navy,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Quality points',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 9,
                ),
              ),
            ],
          ),

          IconButton(
            onPressed: () => _removeCourse(index),
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.redAccent,
              size: 21,
            ),
            tooltip: 'Remove course',
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR ACADEMIC SUMMARY',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'CURRENT GPA',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            _courses.isEmpty ? '--' : gpa.toStringAsFixed(2),
            style: TextStyle(
              color: teal,
              fontSize: 43,
              fontWeight: FontWeight.w900,
            ),
          ),

          const Text(
            'Out of 5.00',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 22),

          Row(
            children: [
              _summaryItem(
                'Courses',
                '${_courses.length}',
              ),
              const SizedBox(width: 12),
              _summaryItem(
                'Credit Units',
                '${totalCreditUnits.toInt()}',
              ),
              const SizedBox(width: 12),
              _summaryItem(
                'Quality Points',
                totalQualityPoints.toStringAsFixed(1),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 7,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: teal.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              'STUDENT TOOLS  /  ACADEMICS',
              style: TextStyle(
                color: navy,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),

          const SizedBox(height: 17),

          Text(
            'Track your grades.',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              color: navy,
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'Add your courses and calculate your GPA instantly.',
            style: TextStyle(
              color: Color(0xFF64748B),
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 24),

          _sectionTitle('ADD NEW COURSE'),

          const SizedBox(height: 13),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFE8ECF2),
              ),
            ),
            child: Column(
              children: [
                TextField(
                  controller: _courseController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: _inputDecoration(
                    'Course code or title',
                    Icons.menu_book_outlined,
                  ),
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _unitController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration(
                          'Credit units',
                          Icons.credit_score_outlined,
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedGrade,
                        decoration: InputDecoration(
                          labelText: 'Grade',
                          filled: true,
                          fillColor: background,
                          contentPadding:
                          const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 16,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: ['A', 'B', 'C', 'D', 'E', 'F']
                            .map(
                              (grade) => DropdownMenuItem(
                            value: grade,
                            child: Text(grade),
                          ),
                        )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedGrade = value;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                SizedBox(
                  height: 51,
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _addCourse,
                    icon: const Icon(Icons.add),
                    label: const Text(
                      'Add Course',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: teal,
                      foregroundColor: navy,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _sectionTitle('YOUR COURSES'),

          const SizedBox(height: 12),

          if (_courses.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: const Color(0xFFE8ECF2),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.school_outlined,
                    color: teal,
                    size: 40,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No courses added yet',
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Add your first course above to get started.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            )
          else
            ..._courses.asMap().entries.map(
                  (entry) => _buildCourseCard(
                entry.value,
                entry.key,
              ),
            ),

          const SizedBox(height: 22),

          _buildSummaryCard(),

          const SizedBox(height: 20),

          Center(
            child: Text(
              'SMART CALCULATOR  •  STUDENT EDITION',
              style: TextStyle(
                color: navy.withValues(alpha: 0.45),
                fontSize: 9,
                letterSpacing: 1,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 15),
        ],
      ),
    );
  }
}
