
abstract class Schedulable {
  void schedule(String date);
}

mixin Evaluatable {
  void assignGrade(Student student, Course course, double grade) {
    student._addGrade(course, grade);
    print('Grade $grade assigned to ${student.name} for ${course.title}');
  }
}

// 1. Abstract Class User
abstract class User {
  String name;
  String email;

  User(this.name, this.email);

  void displayInfo();
}

class Student extends User {
  String studentId;
  // 2. Encapsulation: Private fields
  double _gpa = 0.0;
  final Map<String, double> _grades = {}; // Map to hold Course Code and Grade
  List<Course> registeredCourses = [];

  Student(String name, String email, this.studentId) : super(name, email);

  // 2. Encapsulation: Getter for GPA
  double get gpa => _gpa;

  // 2. Encapsulation: Method to modify private data
  void _addGrade(Course course, double grade) {
    _grades[course.courseCode] = grade;
    _calculateGPA();
  }

  void _calculateGPA() {
    if (_grades.isEmpty) {
      _gpa = 0.0;
    } else {
      double sum = _grades.values.reduce((a, b) => a + b);
      _gpa = sum / _grades.length;
    }
  }

  void enroll(Course course) {
    registeredCourses.add(course);
    course.enrolledStudents.add(this);
    print('$name enrolled in ${course.courseCode}');
  }

  @override
  void displayInfo() {
    print('Student: $name, Email: $email, ID: $studentId, GPA: $_gpa');
  }
}

// 1. Professor Class inheriting from User
// 4. Uses Evaluatable Mixin
class Professor extends User with Evaluatable {
  String professorId;
  String specialty;
  List<Course> assignedCourses = [];

  Professor(String name, String email, this.professorId, this.specialty)
      : super(name, email);

  @override
  void displayInfo() {
    print('Professor: $name, Email: $email, ID: $professorId, Specialty: $specialty');
  }
}

// 3. Static Members & 4. Implements Interface
class Course implements Schedulable {
  String courseCode;
  String title;
  Professor? assignedProfessor;
  List<Student> enrolledStudents = [];

  // 3. Static field to track instance count
  static int courseCount = 0;

  Course(this.courseCode, this.title, this.assignedProfessor) {
    courseCount++;
    assignedProfessor?.assignedCourses.add(this);
  }

  @override
  void schedule(String date) {
    String profName = assignedProfessor != null ? assignedProfessor!.name : "Unknown";
    print('Scheduled $courseCode at $date for Prof. $profName');
  }

  void displayCourseInfo() {
    String profName = assignedProfessor != null ? assignedProfessor!.name : "No Professor";
    print('$courseCode: $title (Professor: $profName)');
  }
}

// 5. Department Class
class Department {
  String name;
  List<Student> students = [];
  List<Professor> professors = [];
  List<Course> courses = [];

  Department(this.name);

  void addStudent(Student s) => students.add(s);
  void addProfessor(Professor p) => professors.add(p);
  void addCourse(Course c) => courses.add(c);

  Student? findStudent(String id) {
    try {
      return students.firstWhere((s) => s.studentId == id);
    } catch (e) {
      return null;
    }
  }

  Course? findCourse(String code) {
    try {
      return courses.firstWhere((c) => c.courseCode == code);
    } catch (e) {
      return null;
    }
  }
}

// 7. Demonstration (Main Function)
void main() {
  print("--- University Management System Demo ---\n");

  // 1. Create and set up one department
  Department csDept = Department("Computer Science");

  // 2. Add Professors
  Professor p1 = Professor("Dr. Smith", "smith@uni.edu", "P001", "AI");
  Professor p2 = Professor("Dr. Jones", "jones@uni.edu", "P002", "Networks");

  csDept.addProfessor(p1);
  csDept.addProfessor(p2);

  // 3. Add Courses (Assigning professors in constructor)
  Course c1 = Course("CS101", "Intro to AI", p1);
  Course c2 = Course("CS201", "Computer Networks", p2);

  csDept.addCourse(c1);
  csDept.addCourse(c2);

  // 4. Add Students
  Student s1 = Student("Alice", "alice@student.edu", "S001");
  Student s2 = Student("Bob", "bob@student.edu", "S002");

  csDept.addStudent(s1);
  csDept.addStudent(s2);

  // 5. Enroll students in courses
  s1.enroll(c1); // Alice in AI
  s1.enroll(c2); // Alice in Networks
  s2.enroll(c1); // Bob in AI

  print("\n--- Scheduling ---");
  // 6. Schedule courses (Interface implementation)
  c1.schedule("2024-07-02 09:00:00");
  c2.schedule("2024-07-03 10:30:00");

  print("\n--- Grading ---");
  // 7. Assign grades (Mixin usage)
  // Dr. Smith assigns grade to Alice
  p1.assignGrade(s1, c1, 95.0);
  // Dr. Jones assigns grade to Alice
  p2.assignGrade(s1, c2, 88.0);

  print("\n--- Display Info (Polymorphism) ---");
  // 8. Demonstrate polymorphism
  List<User> users = [p1, p2, s1, s2];
  for (var user in users) {
    user.displayInfo(); // Calls the specific implementation for each object
  }

  print("\n--- Search & Static Members ---");
  // 9. Search for course
  print("Searching for course CS201:");
  Course? foundCourse = csDept.findCourse("CS201");
  if (foundCourse != null) {
    foundCourse.displayCourseInfo();
  }

  // 10. Print total courses (Static member)
  print("Total courses offered: ${Course.courseCount}");

  // 11. Show Encapsulation
  print("\n--- Encapsulation Check ---");
  print("Alice's GPA (accessed via getter): ${s1.gpa}");
  // Note: We cannot access s1._grades or s1._gpa directly here, which satisfies requirement.
}