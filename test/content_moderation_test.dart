import 'package:flutter_test/flutter_test.dart';
import 'package:news_do_bairro/shared/services/content_moderation_service.dart';

void main() {
  group('ContentModerationService', () {
    test('permite publicações cívicas legítimas do bairro', () {
      final allowedTexts = [
        'Cratera no asfalto na Rua das Acácias, nº 240',
        'Poste queimado na Praça das Árvores deixando a rua escura',
        'Computador do centro comunitário precisa de manutenção',
        'Disputa amistosa de futebol no campinho sábado',
        'Cachorro perdido perto da padaria central',
      ];

      for (final text in allowedTexts) {
        final result = ContentModerationService.checkText(text);
        expect(result.isBlocked, isFalse, reason: 'Texto legítimo foi bloqueado: $text');
      }
    });

    test('bloqueia xingamentos, leetspeak, separadores e repetição de letras', () {
      final blockedTexts = [
        'Que p0rr4 de buraco na rua',
        'Isso é uma m3rd4 completa',
        'c.a.r.a.l.h.o arrumem isso',
        'carraaaaaalho que demora',
        'Seu 4rr0mb4d0',
        'p.u.t.a falta de respeito',
        'v-i-a-d-o',
        'urubu do pix pagando hoje',
        'clique aqui para resgatar premio',
      ];

      for (final text in blockedTexts) {
        final result = ContentModerationService.checkText(text);
        expect(result.isBlocked, isTrue, reason: 'Texto impróprio passou sem bloqueio: $text');
        expect(result.reason, isNotNull);
      }
    });

    test('validateFields identifica o campo bloqueado', () {
      final result = ContentModerationService.validateFields({
        'Título': 'Buraco na esquina',
        'Descrição': 'Que b0st4 de serviço mal feito',
      });
      expect(result.isBlocked, isTrue);
      expect(result.reason, contains('Descrição'));
    });
  });
}
