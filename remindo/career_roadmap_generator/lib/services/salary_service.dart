class SalaryService {
  static String predictSalary(String role, int experience) {
    if (role == "Flutter Developer") {
      if (experience == 0) return "₹3 - ₹6 LPA";
      if (experience <= 2) return "₹6 - ₹12 LPA";
      if (experience <= 5) return "₹12 - ₹25 LPA";
      return "₹25+ LPA";
    }

    if (role == "AI Engineer") {
      if (experience == 0) return "₹5 - ₹10 LPA";
      if (experience <= 2) return "₹10 - ₹20 LPA";
      return "₹20 - ₹50 LPA";
    }

    return "₹4 - ₹15 LPA (Average Market)";
  }
}