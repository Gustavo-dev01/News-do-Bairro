import 'package:flutter_test/flutter_test.dart';
import 'package:news_do_bairro/core/state/app_state.dart';

void main() {
  group('AppState business logic tests', () {
    test('Initial data is populated', () {
      final state = AppState();
      expect(state.occurrences.isNotEmpty, true);
      expect(state.polls.isNotEmpty, true);
      expect(state.contacts.isNotEmpty, true);
      expect(state.notifications.isNotEmpty, true);
      expect(state.user.name, 'Carlos Eduardo Mendes');
    });

    test('Support toggle increments and decrements count', () {
      final state = AppState();
      final occ = state.occurrences.first;
      final initialCount = occ.supportsCount;
      final initialSupported = occ.isSupportedByMe;

      state.toggleSupport(occ.id);
      expect(state.occurrences.first.isSupportedByMe, !initialSupported);
      expect(
        state.occurrences.first.supportsCount,
        initialSupported ? initialCount - 1 : initialCount + 1,
      );
    });

    test('Add comment to occurrence', () {
      final state = AppState();
      final occ = state.occurrences.first;
      final initialCommentsCount = occ.comments.length;

      state.addComment(occ.id, 'Novo comentário de teste dos vizinhos');
      expect(state.occurrences.first.comments.length, initialCommentsCount + 1);
      expect(
        state.occurrences.first.comments.first.text,
        'Novo comentário de teste dos vizinhos',
      );
    });

    test('Create new occurrence generates protocol and adds to feed', () {
      final state = AppState();
      final initialCount = state.occurrences.length;

      final id = state.createOccurrence(
        title: 'Vazamento grave de água',
        description: 'Vazamento no meio da rua.',
        category: 'Vazamento de Água',
        address: 'Rua das Flores, 100',
        isAnonymous: false,
      );

      expect(state.occurrences.length, initialCount + 1);
      expect(state.occurrences.first.id, id);
      expect(state.occurrences.first.title, 'Vazamento grave de água');
      expect(state.lastCreatedProtocol != null, true);
    });

    test('Vote on poll updates percentages and registers user vote', () {
      final state = AppState();
      final poll = state.polls.firstWhere((p) => p.userVotedOptionId == null, orElse: () => state.polls.last);

      state.votePoll(poll.id, 1, 'Justificativa do meu voto');
      expect(state.polls.firstWhere((p) => p.id == poll.id).userVotedOptionId, 1);
    });

    test('Update profile changes user properties', () {
      final state = AppState();
      state.updateProfile(
        name: 'Carlos Mendes Atualizado',
        email: 'carlos.novo@bairro.com',
        phone: '(11) 99999-8888',
        neighborhood: 'Jardim Paulista',
        street: 'Rua Bela Cintra, 50',
        notifyUrgent: false,
        notifyPolls: true,
        notifyMyReports: true,
      );

      expect(state.user.name, 'Carlos Mendes Atualizado');
      expect(state.user.email, 'carlos.novo@bairro.com');
      expect(state.user.neighborhood, 'Jardim Paulista');
      expect(state.user.notifyUrgent, false);
    });

    test('Mark all notifications as read', () {
      final state = AppState();
      state.markAllNotificationsAsRead();
      expect(state.unreadNotificationCount, 0);
    });
  });
}
