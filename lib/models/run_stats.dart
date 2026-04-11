/// Stats collected during a single run, shown on the death screen.
class RunStats {
  final int flagsCollected;
  final int totalFlags;
  final double survivalTime;
  final int currencyEarned;

  const RunStats({
    required this.flagsCollected,
    required this.totalFlags,
    required this.survivalTime,
    required this.currencyEarned,
  });
}
