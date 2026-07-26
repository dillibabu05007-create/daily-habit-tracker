class AppImages {
  // Main Header Background
  static const String headerUrl = 'https://images.unsplash.com/photo-1484480974693-6ca0a78fb36b?w=800&q=80'; // Clean notebook/planning

  // Category Specific Backgrounds
  static const String healthUrl = 'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=500&q=80'; // Fitness/Gym
  static const String workUrl = 'https://images.unsplash.com/photo-1499750310107-5fef28a66643?w=500&q=80'; // Laptop/Productivity
  static const String personalUrl = 'https://images.unsplash.com/photo-1506126613408-eca07ce68773?w=500&q=80'; // Meditation/Yoga
  static const String socialUrl = 'https://images.unsplash.com/photo-1529156069898-49953e39b3ac?w=500&q=80'; // Friends/Connection
  static const String financeUrl = 'https://images.unsplash.com/photo-1579621970563-ebec7560ff3e?w=500&q=80'; // Growth/Savings

  static String getCategoryImageUrl(String category) {
    switch (category) {
      case 'Health':
        return healthUrl;
      case 'Work':
        return workUrl;
      case 'Personal':
        return personalUrl;
      case 'Social':
        return socialUrl;
      case 'Finance':
        return financeUrl;
      default:
        return 'https://images.unsplash.com/photo-1456324504439-39765a4c330c?w=500&q=80'; // Planning/Calendar
    }
  }
}
