class PollOption {
  final int id;
  final String title;
  int votes;
  int percentage;

  PollOption({
    required this.id,
    required this.title,
    required this.votes,
    required this.percentage,
  });
}

class PollArgument {
  final String id;
  final String author;
  final String role;
  final String optionTitle;
  final String text;
  final String time;
  int likes;
  bool isLiked;

  PollArgument({
    required this.id,
    required this.author,
    required this.role,
    required this.optionTitle,
    required this.text,
    required this.time,
    this.likes = 0,
    this.isLiked = false,
  });
}

class CitizenPoll {
  final String id;
  final String title;
  final String description;
  final String entity;
  final String deadline;
  int totalVotes;
  final List<PollOption> options;
  int? userVotedOptionId;
  final List<PollArgument> arguments;

  CitizenPoll({
    required this.id,
    required this.title,
    required this.description,
    required this.entity,
    required this.deadline,
    required this.totalVotes,
    required this.options,
    this.userVotedOptionId,
    required this.arguments,
  });
}
