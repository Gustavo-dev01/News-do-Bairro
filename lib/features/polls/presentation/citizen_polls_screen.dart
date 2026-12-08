import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/state/app_state.dart';
import '../../../models/poll.dart';
import '../../../shared/widgets/app_bottom_nav.dart';
import '../../../shared/widgets/mobile_container.dart';

class CitizenPollsScreen extends StatefulWidget {
  final AppState appState;

  const CitizenPollsScreen({super.key, required this.appState});

  @override
  State<CitizenPollsScreen> createState() => _CitizenPollsScreenState();
}

class _CitizenPollsScreenState extends State<CitizenPollsScreen> {
  @override
  void initState() {
    super.initState();
    widget.appState.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  void _vote(String pollId, int optionId) {
    widget.appState.votePoll(pollId, optionId);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Voto computado com sucesso!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final polls = widget.appState.polls;

    return MobileContainer(
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 1,
          titleSpacing: 16,
          title: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.how_to_vote_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enquetes Cidadãs',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                  Text(
                    'Decisões participativas do bairro',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            if (!isDesktopLayout(context)) ...[
              IconButton(
                icon: const Icon(Icons.notifications_outlined, color: AppColors.textPrimary),
                onPressed: () => context.push('/notificacoes'),
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
        body: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          itemCount: polls.length,
          itemBuilder: (ctx, index) {
            final poll = polls[index];
            return _buildPollCard(poll);
          },
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: 'create_poll_fab',
          onPressed: () => context.push('/criar-enquete'),
          backgroundColor: AppColors.secondary,
          elevation: 4,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, color: Colors.white, size: 30),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      ),
    );
  }

  Widget _buildPollCard(CitizenPoll poll) {
    final hasVoted = poll.userVotedOptionId != null;

    return GestureDetector(
      onTap: () => context.push('/enquete/${poll.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Entity & Deadline
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.badgeBlueBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      poll.entity,
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.badgeBlueText),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      poll.deadline,
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Title
            GestureDetector(
              onTap: () => context.push('/enquete/${poll.id}'),
              child: Text(
                poll.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1.25,
                ),
              ),
            ),

            const SizedBox(height: 6),

            Text(
              poll.description,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.3),
            ),

            const SizedBox(height: 14),

            // Options List
            for (var opt in poll.options)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: hasVoted
                    ? _buildVotedOptionBar(opt, poll.userVotedOptionId == opt.id)
                    : _buildVoteOptionButton(poll.id, opt),
              ),

            const SizedBox(height: 6),

            // Footer with stats and detail button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${poll.totalVotes} votos registrados',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                ),
                TextButton.icon(
                  onPressed: () => context.push('/enquete/${poll.id}'),
                  icon: const Icon(Icons.forum_outlined, size: 16, color: AppColors.primary),
                  label: Text(
                    '${poll.arguments.length} justificativas',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildVotedOptionBar(PollOption opt, bool isUserChoice) {
    return Container(
      decoration: BoxDecoration(
        color: isUserChoice ? const Color(0xFFEFF6FF) : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isUserChoice ? AppColors.primary : AppColors.outline,
          width: isUserChoice ? 1.5 : 1,
        ),
      ),
      child: Stack(
        children: [
          // Progress Fill
          FractionallySizedBox(
            widthFactor: (opt.percentage / 100.0).clamp(0.0, 1.0),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: isUserChoice ? AppColors.primary.withValues(alpha: 0.15) : Colors.black.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      if (isUserChoice) ...[
                        const Icon(Icons.check_circle, size: 16, color: AppColors.primary),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        child: Text(
                          opt.title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isUserChoice ? FontWeight.w700 : FontWeight.w500,
                            color: isUserChoice ? AppColors.primary : AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${opt.percentage}%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isUserChoice ? AppColors.primary : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoteOptionButton(String pollId, PollOption opt) {
    return InkWell(
      onTap: () => _vote(pollId, opt.id),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.outline),
        ),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.textSecondary, width: 2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                opt.title,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
