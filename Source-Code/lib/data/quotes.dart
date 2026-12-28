class DailyQuote {
  final String text;
  final String subtitle;

  const DailyQuote(this.text, this.subtitle);
}

class AppQuotes {
  static const List<DailyQuote> daily = [
    DailyQuote(
      'Your worries can wait until your 15-minute window.',
      'You are allowed to enjoy the hours in between.',
    ),
    DailyQuote(
      'A thought is not a forecast.',
      'Most worries feel louder than they actually turn out to be.',
    ),
    DailyQuote(
      'Give attention to what you can shape, and rest from what you cannot.',
      'Small, calm actions beat endless overthinking.',
    ),
    DailyQuote(
      'You do not have to solve the whole week today.',
      'Focus on one gentle next step right in front of you.',
    ),
    DailyQuote(
      'Parking a worry is not ignoring it — it is respecting your peace.',
      'You will give it focused time when your window opens.',
    ),
    DailyQuote(
      'Progress looks like shorter spirals and faster returns to calm.',
      'Every time you postpone a worry, you train your mind.',
    ),
    DailyQuote(
      'Uncertainty feels uncomfortable, yet you have handled uncertain days before.',
      'Trust your future self inside the Worry Window.',
    ),
    DailyQuote(
      'Rest is productive when your mind has been working overtime.',
      'Exhale slowly and let today be a little lighter.',
    ),
    DailyQuote(
      'Worry asks "what if it goes wrong?" — wisdom asks "what small step helps?"',
      'Turn spirals into manageable checklists.',
    ),
    DailyQuote(
      'Not every problem needs an emergency meeting in your mind.',
      'Save it for your scheduled 15 minutes.',
    ),
  ];

  static DailyQuote forDate(DateTime date) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
    return daily[dayOfYear % daily.length];
  }
}
