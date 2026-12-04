import 'package:flutter/foundation.dart';
import '../../models/occurrence.dart';
import '../../models/poll.dart';
import '../../models/contact.dart';
import '../../models/notification_item.dart';
import '../../models/user_profile.dart';

class AppState extends ChangeNotifier {
  UserProfile _user = UserProfile(
    name: 'Carlos Eduardo Mendes',
    email: 'morador.central@bairro.com',
    phone: '(11) 98765-4321',
    neighborhood: 'Jardim das Flores & Centro',
    street: 'Rua das Acácias, nº 240',
    isVerified: true,
    yearsActive: 2,
    reportsSubmitted: 7,
    reportsResolved: 5,
    pollsVoted: 14,
  );

  UserProfile get user => _user;

  // ---------------- Autenticação (local, em memória) ----------------
  bool _loggedIn = false;
  bool get isLoggedIn => _loggedIn;

  late final Map<String, _Account> _accounts = {
    'morador.central@bairro.com': _Account('12345678', _user),
  };

  static bool isValidEmail(String v) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(v.trim());

  bool emailExists(String email) => _accounts.containsKey(email.trim().toLowerCase());

  /// Retorna true se e-mail/senha conferem.
  bool login(String email, String password) {
    final acc = _accounts[email.trim().toLowerCase()];
    if (acc == null || acc.password != password) return false;
    _user = acc.profile;
    _loggedIn = true;
    notifyListeners();
    return true;
  }

  /// Cria a conta e já inicia a sessão. Retorna mensagem de erro, ou null se OK.
  String? register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String neighborhood,
  }) {
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) return 'Este e-mail já está cadastrado.';
    final profile = UserProfile(
      name: name.trim(),
      email: key,
      phone: phone.trim(),
      neighborhood: neighborhood,
      street: '',
      isVerified: false,
      yearsActive: 0,
      reportsSubmitted: 0,
      reportsResolved: 0,
      pollsVoted: 0,
    );
    _accounts[key] = _Account(password, profile);
    _user = profile;
    _loggedIn = true;
    notifyListeners();
    return null;
  }

  void logout() {
    _loggedIn = false;
    notifyListeners();
  }

  String? _lastCreatedProtocol;
  String? get lastCreatedProtocol => _lastCreatedProtocol;

  final List<Occurrence> _occurrences = [
    Occurrence(
      id: '8492',
      protocol: '#NB-2026-08492',
      title: 'Cratera no asfalto danificando veículos na descida da rua',
      description:
          'O buraco aumentou com as chuvas de ontem e já causou furos de pneus em pelo menos 3 carros de moradores. Risco iminente para motociclistas e ciclistas à noite.',
      category: 'Buraco no Asfalto',
      address: 'Rua das Acácias, nº 240',
      mapX: 0.38,
      mapY: 0.42,
      timeAgo: 'há 45 min',
      status: 'Em análise',
      supportsCount: 48,
      isSupportedByMe: true,
      authorName: 'Carlos Eduardo Mendes (Você)',
      isAnonymous: false,
      photoCount: 2,
      imageType: 'pothole',
      timeline: [
        TimelineStep(
          title: 'Relato Registrado pelo Morador',
          time: 'Hoje às 08:56',
          subtitle: '48 apoios validados pela comunidade',
          isCompleted: true,
        ),
        TimelineStep(
          title: 'Encaminhado à Secretaria de Obras',
          time: 'Hoje às 09:15',
          subtitle: 'Protocolo oficial municipal NB-2026-08492 gerado',
          isCompleted: true,
          isCurrent: true,
        ),
        TimelineStep(
          title: 'Vistoria e Reparo no Local',
          time: 'Previsão: até 48 horas úteis',
          subtitle: 'Equipe de tapa-buracos escalada',
          isCompleted: false,
        ),
      ],
      comments: [
        OccurrenceComment(
          id: 'c1',
          author: 'Marcos Vinicius',
          role: 'Vizinho da Rua das Acácias',
          text:
              'Passei por lá hoje cedo e quase quebrei a suspensão do carro. Precisamos de urgência!',
          time: 'há 30 min',
          likes: 8,
          isLiked: true,
        ),
        OccurrenceComment(
          id: 'c2',
          author: 'Ana Paula Silveira',
          role: 'Comerciante local',
          text:
              'Já sinalizamos com galhos para evitar acidentes graves até a prefeitura chegar.',
          time: 'há 18 min',
          likes: 5,
        ),
      ],
    ),
    Occurrence(
      id: '8490',
      protocol: '#NB-2026-08490',
      title: 'Lâmpadas queimadas na Praça das Árvores gerando escuridão',
      description:
          'Três postes consecutivos estão apagados há quase duas semanas ao redor do parquinho infantil. A praça fica totalmente escura a partir das 18h.',
      category: 'Iluminação Pública',
      address: 'Praça das Árvores, s/n',
      mapX: 0.28,
      mapY: 0.36,
      timeAgo: 'há 2 horas',
      status: 'Em andamento',
      supportsCount: 32,
      isSupportedByMe: false,
      authorName: 'Mariana Duarte',
      isAnonymous: false,
      photoCount: 1,
      imageType: 'lighting',
      timeline: [
        TimelineStep(
          title: 'Relato Registrado pelo Morador',
          time: 'Ontem às 19:30',
          subtitle: '32 apoios comunitários',
          isCompleted: true,
        ),
        TimelineStep(
          title: 'Encaminhado ao Disk Iluminação',
          time: 'Hoje às 08:00',
          subtitle: 'Ordem de serviço nº 1092 emitida',
          isCompleted: true,
        ),
        TimelineStep(
          title: 'Troca de Luminárias LED',
          time: 'Hoje até às 18:00',
          subtitle: 'Caminhão com cesto aéreo em deslocamento',
          isCompleted: false,
          isCurrent: true,
        ),
      ],
      comments: [
        OccurrenceComment(
          id: 'c3',
          author: 'Carlos Eduardo Mendes',
          role: 'Morador Ativo',
          text: 'Confirmo a escuridão. À noite os idosos não conseguem caminhar com segurança.',
          time: 'há 1 hora',
          likes: 4,
        ),
      ],
    ),
    Occurrence(
      id: '8485',
      protocol: '#NB-2026-08485',
      title: 'Descarte irregular de entulho e restos de obra na calçada',
      description:
          'Entulho de alvenaria e galhos de podas bloqueiam completamente a passagem de pedestres, obrigando cadeirantes e pedestres a andarem pelo leito carroçável.',
      category: 'Entulho e Limpeza',
      address: 'Rua Ipê Amarelo, nº 78',
      mapX: 0.65,
      mapY: 0.70,
      timeAgo: 'há 4 horas',
      status: 'Em análise',
      supportsCount: 19,
      isSupportedByMe: false,
      authorName: 'Morador Anônimo',
      isAnonymous: true,
      photoCount: 2,
      imageType: 'trash',
      timeline: [
        TimelineStep(
          title: 'Relato Registrado pelo Morador',
          time: 'Hoje às 06:10',
          subtitle: '19 apoios validados',
          isCompleted: true,
          isCurrent: true,
        ),
        TimelineStep(
          title: 'Fiscalização de Posturas Urbanas',
          time: 'Em triagem',
          subtitle: 'Notificação do proprietário e recolhimento',
          isCompleted: false,
        ),
      ],
      comments: [],
    ),
    Occurrence(
      id: '8470',
      protocol: '#NB-2026-08470',
      title: 'Vazamento de água limpa jorrando no meio-fio',
      description:
          'Cano da concessionária quebrou durante a madrugada. Muita água tratada está descendo a sarjeta ininterruptamente.',
      category: 'Vazamento de Água',
      address: 'Av. Brasil, altura do nº 500',
      mapX: 0.78,
      mapY: 0.28,
      timeAgo: 'ontem',
      status: 'Resolvido',
      supportsCount: 65,
      isSupportedByMe: true,
      authorName: 'Carlos Eduardo Mendes (Você)',
      isAnonymous: false,
      photoCount: 1,
      imageType: 'water',
      timeline: [
        TimelineStep(
          title: 'Relato Registrado',
          time: 'Ontem às 07:15',
          subtitle: '65 apoios comunitários',
          isCompleted: true,
        ),
        TimelineStep(
          title: 'Concessionária Acionada',
          time: 'Ontem às 08:30',
          subtitle: 'Equipe de emergência no local',
          isCompleted: true,
        ),
        TimelineStep(
          title: 'Reparo Finalizado e Hidrômetro Selado',
          time: 'Ontem às 15:40',
          subtitle: 'Vazamento sanado e asfalto recomposto',
          isCompleted: true,
        ),
      ],
      comments: [
        OccurrenceComment(
          id: 'c4',
          author: 'Sabesp / DAE',
          role: 'Canal Oficial da Concessionária',
          text: 'Vazamento reparado pela equipe às 15h30. Agradecemos o relato do morador.',
          time: 'ontem às 16:00',
          likes: 22,
        ),
      ],
    ),
  ];

  List<Occurrence> get occurrences => List.unmodifiable(_occurrences);

  final List<CitizenPoll> _polls = [
    CitizenPoll(
      id: '18',
      title: 'Qual praça deve receber revitalização este mês?',
      description:
          r'A Prefeitura disponibilizou R$ 85.000 do fundo comunitário para a praça mais votada pelos moradores. O projeto inclui novo parquinho com grama sintética, iluminação em LED e academia ao ar livre.',
      entity: 'Enquete Oficial • Prefeitura & Associação',
      deadline: 'Encerra em 3 dias',
      totalVotes: 395,
      userVotedOptionId: 1,
      options: [
        PollOption(
          id: 1,
          title: 'Praça das Árvores (Rua das Flores)',
          votes: 214,
          percentage: 54,
        ),
        PollOption(
          id: 2,
          title: 'Praça da Juventude (Av. Principal)',
          votes: 126,
          percentage: 32,
        ),
        PollOption(
          id: 3,
          title: 'Largo São Sebastião (Vila Nova)',
          votes: 55,
          percentage: 14,
        ),
      ],
      arguments: [
        PollArgument(
          id: 'a1',
          author: 'Mariana Souza',
          role: 'Mãe e moradora há 6 anos',
          optionTitle: 'Praça das Árvores',
          text:
              'A Praça das Árvores reúne muitas crianças aos finais de semana e a iluminação atual é muito precária. O novo parquinho com grama sintética será um ganho enorme!',
          time: 'há 2 horas',
          likes: 28,
          isLiked: true,
        ),
        PollArgument(
          id: 'a2',
          author: 'Roberto Dias',
          role: 'Líder comunitário local',
          optionTitle: 'Praça da Juventude',
          text:
              'A Praça da Juventude possui muito espaço plano ocioso que comporta a quadra poliesportiva e a academia para idosos.',
          time: 'há 4 horas',
          likes: 12,
        ),
      ],
    ),
    CitizenPoll(
      id: '19',
      title: 'Implantação de lombada redutora de velocidade na Rua das Acácias?',
      description:
          'Moradores solicitaram lombada física próximo à escola infantil devido ao excesso de velocidade de veículos nos horários de pico.',
      entity: 'Departamento de Trânsito Municipal',
      deadline: 'Encerra em 5 dias',
      totalVotes: 218,
      userVotedOptionId: null,
      options: [
        PollOption(
          id: 1,
          title: 'Sim, instalar lombada tipo quebra-molas',
          votes: 168,
          percentage: 77,
        ),
        PollOption(
          id: 2,
          title: 'Não, prefiro semáforo ou radar eletrônico',
          votes: 38,
          percentage: 17,
        ),
        PollOption(
          id: 3,
          title: 'Manter como está',
          votes: 12,
          percentage: 6,
        ),
      ],
      arguments: [
        PollArgument(
          id: 'a3',
          author: 'Fernanda Lima',
          role: 'Diretora da Escola Municipal',
          optionTitle: 'Sim, instalar lombada',
          text: 'Prioridade máxima para a segurança das crianças que atravessam na faixa na saída das aulas.',
          time: 'ontem',
          likes: 45,
        ),
      ],
    ),
  ];

  List<CitizenPoll> get polls => List.unmodifiable(_polls);

  final List<EmergencyContact> _contacts = [
    // Vitals
    EmergencyContact(
      id: 'em-1',
      name: 'Polícia Militar',
      category: 'Emergência Vital',
      number: '190',
      description: 'Atendimento emergencial de segurança pública e policiamento imediato.',
      schedule: '24 horas • Ligação gratuita',
      isVital: true,
      iconName: 'local_police',
    ),
    EmergencyContact(
      id: 'em-2',
      name: 'SAMU Emergência',
      category: 'Emergência Vital',
      number: '192',
      description: 'Socorro médico de urgência e ambulâncias com equipe médica.',
      schedule: '24 horas • Ligação gratuita',
      isVital: true,
      iconName: 'ambulance',
    ),
    EmergencyContact(
      id: 'em-3',
      name: 'Corpo de Bombeiros',
      category: 'Emergência Vital',
      number: '193',
      description: 'Incêndios, resgates, vazamentos de gás e acidentes com vítimas.',
      schedule: '24 horas • Ligação gratuita',
      isVital: true,
      iconName: 'fire_truck',
    ),
    // Serviços Públicos
    EmergencyContact(
      id: 'em-4',
      name: 'Defesa Civil',
      category: 'Serviços Públicos',
      number: '199',
      description: 'Alertas de enchentes, quedas de árvores e risco de deslizamento.',
      schedule: '24 horas • Ligação gratuita',
      iconName: 'shield',
    ),
    EmergencyContact(
      id: 'em-5',
      name: 'Disk Iluminação Pública',
      category: 'Serviços Públicos',
      number: '0800 770 1234',
      description: 'Troca de lâmpadas queimadas e manutenção de postes na via pública.',
      schedule: 'Seg a Sex das 07h às 22h, Sáb das 08h às 14h',
      iconName: 'lightbulb',
    ),
    EmergencyContact(
      id: 'em-6',
      name: 'Concessionária de Água (Sabesp/DAE)',
      category: 'Serviços Públicos',
      number: '0800 011 9911',
      description: 'Vazamentos na rua, falta d’água e desobstrução de esgoto.',
      schedule: '24 horas • Ligação gratuita',
      iconName: 'water_drop',
    ),
    EmergencyContact(
      id: 'em-7',
      name: 'Guarda Civil Municipal',
      category: 'Serviços Públicos',
      number: '153',
      description: 'Patrulhamento preventivo, ronda escolar e proteção de praças.',
      schedule: '24 horas • Ligação gratuita',
      iconName: 'security',
    ),
    EmergencyContact(
      id: 'em-8',
      name: 'UBS / Posto de Saúde Central',
      category: 'Saúde & Comunidade',
      number: '(11) 4567-8900',
      description: 'Consultas de triagem, vacinação e atendimento médico básico do bairro.',
      schedule: 'Seg a Sex das 07h às 19h',
      iconName: 'local_hospital',
    ),
  ];

  List<EmergencyContact> get contacts => List.unmodifiable(_contacts);

  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: 'n1',
      title: 'Guarda Municipal reforça patrulhamento',
      message: 'Ronda especial iniciada na Praça das Árvores após solicitação dos moradores no aplicativo.',
      timeAgo: 'há 20 min',
      section: 'Hoje',
      category: NotificationCategory.security,
      badgeText: 'Alerta de Segurança',
      isRead: false,
    ),
    NotificationItem(
      id: 'n2',
      title: 'Sua Ocorrência #8492 foi atualizada',
      message: 'A demanda de cratera no asfalto foi encaminhada para a Secretaria de Obras com prazo de 48h.',
      timeAgo: 'há 45 min',
      section: 'Hoje',
      category: NotificationCategory.update,
      badgeText: 'Protocolo #8492',
      isRead: false,
      targetRoute: '/ocorrencia/8492',
    ),
    NotificationItem(
      id: 'n3',
      title: 'Nova Consulta Pública Aberta',
      message: 'Vote na escolha da praça que receberá revitalização neste mês com R\$ 85.000 em melhorias.',
      timeAgo: 'ontem',
      section: 'Esta Semana',
      category: NotificationCategory.poll,
      badgeText: 'Orçamento Cidadão',
      isRead: true,
      targetRoute: '/enquete/18',
    ),
    NotificationItem(
      id: 'n4',
      title: 'Alerta de Chuvas Fortes da Defesa Civil',
      message: 'Previsão de precipitação elevada com ventos. Evite estacionar sob árvores grandes.',
      timeAgo: 'há 2 dias',
      section: 'Esta Semana',
      category: NotificationCategory.weather,
      badgeText: 'Defesa Civil 199',
      isRead: true,
    ),
  ];

  List<NotificationItem> get notifications => List.unmodifiable(_notifications);

  int get unreadNotificationCount => _notifications.where((n) => !n.isRead).length;

  // Actions
  void toggleSupport(String occurrenceId) {
    final index = _occurrences.indexWhere((o) => o.id == occurrenceId);
    if (index != -1) {
      final o = _occurrences[index];
      final newSupported = !o.isSupportedByMe;
      final newCount = newSupported ? o.supportsCount + 1 : o.supportsCount - 1;
      _occurrences[index] = o.copyWith(
        isSupportedByMe: newSupported,
        supportsCount: newCount,
      );
      notifyListeners();
    }
  }

  void addComment(String occurrenceId, String text) {
    if (text.trim().isEmpty) return;
    final index = _occurrences.indexWhere((o) => o.id == occurrenceId);
    if (index != -1) {
      final o = _occurrences[index];
      final newComment = OccurrenceComment(
        id: 'c_${DateTime.now().millisecondsSinceEpoch}',
        author: _user.name,
        role: 'Morador Ativo',
        text: text.trim(),
        time: 'agora mesmo',
        likes: 0,
        isLiked: false,
      );
      final updatedComments = [newComment, ...o.comments];
      _occurrences[index] = o.copyWith(comments: updatedComments);
      notifyListeners();
    }
  }

  void toggleCommentLike(String occurrenceId, String commentId) {
    final oIndex = _occurrences.indexWhere((o) => o.id == occurrenceId);
    if (oIndex != -1) {
      final comments = _occurrences[oIndex].comments;
      final cIndex = comments.indexWhere((c) => c.id == commentId);
      if (cIndex != -1) {
        final c = comments[cIndex];
        c.isLiked = !c.isLiked;
        c.likes = c.isLiked ? c.likes + 1 : c.likes - 1;
        notifyListeners();
      }
    }
  }

  void deleteOccurrence(String occurrenceId) {
    _occurrences.removeWhere((o) => o.id == occurrenceId);
    _user = _user.copyWith(reportsSubmitted: _user.reportsSubmitted - 1);
    notifyListeners();
  }

  String createOccurrence({
    required String title,
    required String description,
    required String category,
    required String address,
    required bool isAnonymous,
    int photoCount = 1,
    double? latitude,
    double? longitude,
  }) {
    final nextId = (8500 + _occurrences.length).toString();
    final protocol = '#NB-2026-0$nextId';
    _lastCreatedProtocol = protocol;

    final newOccurrence = Occurrence(
      latitude: latitude,
      longitude: longitude,
      id: nextId,
      protocol: protocol,
      title: title,
      description: description,
      category: category,
      address: address,
      mapX: 0.50,
      mapY: 0.50,
      timeAgo: 'agora mesmo',
      status: 'Em análise',
      supportsCount: 0,
      isSupportedByMe: false,
      authorName: isAnonymous ? 'Morador Anônimo' : _user.name,
      isAnonymous: isAnonymous,
      photoCount: photoCount,
      timeline: [
        TimelineStep(
          title: 'Relato Registrado pelo Morador',
          time: 'Agora',
          subtitle: 'Protocolo gerado no News do Bairro',
          isCompleted: true,
          isCurrent: true,
        ),
        TimelineStep(
          title: 'Encaminhamento à Subprefeitura',
          time: 'Em triagem',
          subtitle: 'Aguardando validação dos técnicos municipais',
          isCompleted: false,
        ),
        TimelineStep(
          title: 'Agendamento de Reparo',
          time: 'Previsão de 48h úteis',
          subtitle: 'Ordem de serviço em fila',
          isCompleted: false,
        ),
      ],
      comments: [],
    );

    _occurrences.insert(0, newOccurrence);
    _user = _user.copyWith(reportsSubmitted: _user.reportsSubmitted + 1);

    _notifications.insert(
      0,
      NotificationItem(
        id: 'n_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Ocorrência registrada com sucesso',
        message: 'Seu relato "$title" gerou o protocolo $protocol.',
        timeAgo: 'agora',
        section: 'Hoje',
        category: NotificationCategory.update,
        badgeText: protocol,
        isRead: false,
        targetRoute: '/ocorrencia/$nextId',
      ),
    );

    notifyListeners();
    return nextId;
  }

  String createAnnouncement({
    required String title,
    required String content,
    required String category,
  }) {
    final nextId = (8500 + _occurrences.length).toString();
    final protocol = '#NB-TXT-0$nextId';
    _lastCreatedProtocol = protocol;

    final newOccurrence = Occurrence(
      id: nextId,
      protocol: protocol,
      title: title,
      description: content,
      category: category,
      address: _user.neighborhood,
      mapX: 0.45,
      mapY: 0.55,
      timeAgo: 'agora mesmo',
      status: 'Publicado',
      supportsCount: 0,
      isSupportedByMe: false,
      authorName: _user.name,
      isAnonymous: false,
      photoCount: 0,
      timeline: [
        TimelineStep(
          title: 'Comunicado Publicado',
          time: 'Agora',
          subtitle: 'Visível no mural comunitário',
          isCompleted: true,
        ),
      ],
      comments: [],
    );

    _occurrences.insert(0, newOccurrence);
    notifyListeners();
    return nextId;
  }

  String createPoll({
    required String title,
    required String description,
    required String entity,
    required String deadline,
    required List<String> optionTitles,
  }) {
    final nextId = (20 + _polls.length).toString();
    final options = <PollOption>[
      for (int i = 0; i < optionTitles.length; i++)
        PollOption(id: i + 1, title: optionTitles[i], votes: 0, percentage: 0),
    ];

    final newPoll = CitizenPoll(
      id: nextId,
      title: title,
      description: description,
      entity: entity,
      deadline: deadline,
      totalVotes: 0,
      options: options,
      arguments: [],
    );

    _polls.insert(0, newPoll);

    _notifications.insert(
      0,
      NotificationItem(
        id: 'n_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Nova enquete publicada',
        message: 'Sua enquete "$title" já está disponível para votação no bairro.',
        timeAgo: 'agora',
        section: 'Hoje',
        category: NotificationCategory.poll,
        badgeText: 'Enquete',
        isRead: false,
        targetRoute: '/enquete/$nextId',
      ),
    );

    notifyListeners();
    return nextId;
  }

  void votePoll(String pollId, int optionId, [String? optionalArgument]) {
    final pIndex = _polls.indexWhere((p) => p.id == pollId);
    if (pIndex != -1) {
      final p = _polls[pIndex];
      p.userVotedOptionId = optionId;

      // Recalculate votes
      int total = 0;
      for (var opt in p.options) {
        if (opt.id == optionId) {
          opt.votes += 1;
        }
        total += opt.votes;
      }

      for (var opt in p.options) {
        opt.percentage = total > 0 ? ((opt.votes / total) * 100).round() : 0;
      }
      p.totalVotes = total;

      if (optionalArgument != null && optionalArgument.trim().isNotEmpty) {
        final chosenOption = p.options.firstWhere((o) => o.id == optionId);
        p.arguments.insert(
          0,
          PollArgument(
            id: 'arg_${DateTime.now().millisecondsSinceEpoch}',
            author: _user.name,
            role: 'Morador Ativo',
            optionTitle: chosenOption.title,
            text: optionalArgument.trim(),
            time: 'agora mesmo',
            likes: 1,
            isLiked: true,
          ),
        );
      }

      _user = _user.copyWith(pollsVoted: _user.pollsVoted + 1);
      notifyListeners();
    }
  }

  void addPollArgument(String pollId, String text, String optionTitle) {
    final pIndex = _polls.indexWhere((p) => p.id == pollId);
    if (pIndex != -1 && text.trim().isNotEmpty) {
      _polls[pIndex].arguments.insert(
        0,
        PollArgument(
          id: 'arg_${DateTime.now().millisecondsSinceEpoch}',
          author: _user.name,
          role: 'Morador Ativo',
          optionTitle: optionTitle,
          text: text.trim(),
          time: 'agora mesmo',
          likes: 0,
        ),
      );
      notifyListeners();
    }
  }

  void toggleArgumentLike(String pollId, String argumentId) {
    final pIndex = _polls.indexWhere((p) => p.id == pollId);
    if (pIndex != -1) {
      final args = _polls[pIndex].arguments;
      final aIndex = args.indexWhere((a) => a.id == argumentId);
      if (aIndex != -1) {
        final arg = args[aIndex];
        arg.isLiked = !arg.isLiked;
        arg.likes = arg.isLiked ? arg.likes + 1 : arg.likes - 1;
        notifyListeners();
      }
    }
  }

  void updateAvatar(String avatarPath) {
    final old = _user;
    _user = _user.copyWith(avatarPath: avatarPath);
    final oldKey = _accounts.entries
        .where((e) => identical(e.value.profile, old))
        .map((e) => e.key)
        .firstOrNull;
    if (oldKey != null) {
      _accounts[oldKey]!.profile = _user;
    }
    notifyListeners();
  }

  void updateProfile({
    required String name,
    required String email,
    required String phone,
    required String neighborhood,
    required String street,
    required bool notifyUrgent,
    required bool notifyPolls,
    required bool notifyMyReports,
    String? avatarPath,
  }) {
    final old = _user;
    _user = _user.copyWith(
      name: name,
      email: email,
      phone: phone,
      neighborhood: neighborhood,
      street: street,
      notifyUrgent: notifyUrgent,
      notifyPolls: notifyPolls,
      notifyMyReports: notifyMyReports,
      avatarPath: avatarPath,
    );
    final oldKey = _accounts.entries.where((e) => identical(e.value.profile, old)).map((e) => e.key).firstOrNull;
    if (oldKey != null) {
      final acc = _accounts.remove(oldKey)!;
      acc.profile = _user;
      _accounts[email.trim().toLowerCase()] = acc;
    }
    notifyListeners();
  }

  void markNotificationAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1 && !_notifications[index].isRead) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void markAllNotificationsAsRead() {
    for (var n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }
}


class _Account {
  String password;
  UserProfile profile;
  _Account(this.password, this.profile);
}
