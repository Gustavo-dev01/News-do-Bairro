enum ModerationCategory {
  profanity,
  hateSpeech,
  sexualContent,
  violenceAndCrime,
  scamAndSpam,
}

class ModerationResult {
  final bool isBlocked;
  final ModerationCategory? category;
  final String? reason;

  const ModerationResult.allowed()
      : isBlocked = false,
        category = null,
        reason = null;

  const ModerationResult.blocked({
    required this.category,
    required this.reason,
  }) : isBlocked = true;
}

class ContentModerationService {
  static const Map<String, String> _diacritics = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
    'ñ': 'n',
  };

  static const Map<String, String> _leetMap = {
    '@': 'a',
    '4': 'a',
    '^': 'a',
    '8': 'b',
    '(': 'c',
    '<': 'c',
    '[': 'c',
    '3': 'e',
    '&': 'e',
    '€': 'e',
    '6': 'g',
    '9': 'g',
    '!': 'i',
    '1': 'i',
    '|': 'i',
    '0': 'o',
    '5': 's',
    '\$': 's',
    '7': 't',
    '+': 't',
  };

  static const Map<ModerationCategory, List<String>> _restrictedWords = {
    ModerationCategory.profanity: [
      'caralho',
      'kralho',
      'krai',
      'keralho',
      'porra',
      'purra',
      'porram',
      'bosta',
      'merda',
      'puta',
      'putaria',
      'putasso',
      'pata',
      'pota',
      'foder',
      'fuder',
      'foda',
      'fudeu',
      'fudido',
      'cu',
      'buceta',
      'bucs',
      'biceta',
      'desgraca',
      'arrombado',
      'idiota',
      'burro',
      'corno',
      'otario',
      'babaca',
      'imundo',
      'fdp',
      'vsf',
      'pqp',
      'tnc',
      'kct',
      'cacete',
      'vagabundo',
      'piranha',
    ],
    ModerationCategory.hateSpeech: [
      'viado',
      'veado',
      'bicha',
      'sapatao',
      'traveco',
      'macaco',
      'retardado',
      'mongol',
      'aleijado',
    ],
    ModerationCategory.sexualContent: [
      'transar',
      'gozar',
      'punheta',
      'pinheta',
      'peteca',
      'orgia',
      'pornografia',
      'porno',
      'gostosa',
      'gostoso',
      'mandanudes',
    ],
    ModerationCategory.violenceAndCrime: [
      'matar',
      'morrer',
      'estuprar',
      'espancar',
      'suicidio',
      'cocaina',
      'crack',
      'maconha',
      'fuzil',
      'fizil',
      'pistola',
      'sequestro',
      'bomba',
    ],
    ModerationCategory.scamAndSpam: [],
  };

  static const Map<ModerationCategory, List<String>> _restrictedPhrases = {
    ModerationCategory.hateSpeech: [
      'preto imundo',
    ],
    ModerationCategory.sexualContent: [
      'manda nudes',
      'quer transar',
    ],
    ModerationCategory.violenceAndCrime: [
      'se matar',
      'vender droga',
    ],
    ModerationCategory.scamAndSpam: [
      'pix antecipado',
      'ganhe dinheiro facil',
      'dobro do dinheiro',
      'urubu do pix',
      'clique aqui',
      'resgatar premio',
      'senha da conta',
      'cartao de credito',
      'compra aprovada',
    ],
  };

  static String _categoryMessage(ModerationCategory category, {String? fieldLabel}) {
    final prefix = fieldLabel != null ? 'O campo "$fieldLabel" contém ' : 'O texto contém ';
    switch (category) {
      case ModerationCategory.profanity:
        return '${prefix}palavrões ou termos ofensivos não permitidos no aplicativo.';
      case ModerationCategory.hateSpeech:
        return '${prefix}termos de discurso de ódio ou preconceito, o que viola as diretrizes da comunidade.';
      case ModerationCategory.sexualContent:
        return '${prefix}conteúdo sexual impróprio ou assédio, não permitido nas publicações.';
      case ModerationCategory.violenceAndCrime:
        return '${prefix}termos relacionados a violência, ameaças ou crimes não permitidos.';
      case ModerationCategory.scamAndSpam:
        return '${prefix}expressões associadas a golpes financeiros ou spam.';
    }
  }

  /// Normalizes accents, leetspeak, and `()` -> `o` while preserving word boundaries.
  static String normalizeText(String input) {
    var text = input.toLowerCase().replaceAll('()', 'o');
    final buffer = StringBuffer();
    for (final rune in text.runes) {
      final ch = String.fromCharCode(rune);
      final noAccent = _diacritics[ch] ?? ch;
      final unleet = _leetMap[noAccent] ?? noAccent;
      buffer.write(unleet);
    }
    return buffer.toString();
  }

  /// Collapses consecutive repeated letters (e.g., `carraaaaaalho` -> `caralho`).
  static String _collapseRepeats(String input) {
    return input.replaceAllMapped(
      RegExp(r'([a-z])\1+'),
      (m) => m.group(1)!,
    );
  }

  static List<String> _extractTokens(String normalized) {
    // Replace non-alphanumeric separators between words with spaces.
    final spaced = normalized.replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
    if (spaced.isEmpty) return const [];
    return spaced.split(RegExp(r'\s+'));
  }

  /// Detects obfuscated single words written with dots/hyphens/underscores like `p.u.t.a` or `c-u`.
  static List<String> _extractDeobfuscatedTokens(String normalized) {
    final tokens = <String>[];
    final obfuscatedPattern = RegExp(r'\b(?:[a-z][.\-_*]+){1,}[a-z]\b');
    for (final match in obfuscatedPattern.allMatches(normalized)) {
      final joined = match.group(0)!.replaceAll(RegExp(r'[.\-_*]+'), '');
      if (joined.isNotEmpty) {
        tokens.add(joined);
      }
    }
    return tokens;
  }

  static ModerationResult checkText(String input, {String? fieldLabel}) {
    if (input.trim().isEmpty) {
      return const ModerationResult.allowed();
    }

    final normalized = normalizeText(input);
    final spaced = normalized.replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
    final collapsedSpaced = _collapseRepeats(spaced);

    // 1. Check multi-word phrases (allowing repeated chars or punctuation).
    for (final entry in _restrictedPhrases.entries) {
      for (final phrase in entry.value) {
        final collapsedPhrase = _collapseRepeats(phrase);
        final pattern = RegExp('\\b${RegExp.escape(phrase)}\\b');
        final collapsedPattern = RegExp('\\b${RegExp.escape(collapsedPhrase)}\\b');
        if (pattern.hasMatch(spaced) || collapsedPattern.hasMatch(collapsedSpaced)) {
          return ModerationResult.blocked(
            category: entry.key,
            reason: _categoryMessage(entry.key, fieldLabel: fieldLabel),
          );
        }
      }
    }

    // 2. Collect word tokens + deobfuscated separated words (e.g. `p.u.t.a`, `c-u`).
    final allTokens = <String>{
      ..._extractTokens(normalized),
      ..._extractDeobfuscatedTokens(normalized),
    };
    final collapsedTokens = allTokens.map(_collapseRepeats).toSet();

    for (final entry in _restrictedWords.entries) {
      for (final word in entry.value) {
        final collapsedWord = _collapseRepeats(word);
        if (allTokens.contains(word) || collapsedTokens.contains(collapsedWord)) {
          return ModerationResult.blocked(
            category: entry.key,
            reason: _categoryMessage(entry.key, fieldLabel: fieldLabel),
          );
        }
      }
    }

    return const ModerationResult.allowed();
  }

  static ModerationResult validateFields(Map<String, String> fields) {
    for (final entry in fields.entries) {
      final result = checkText(entry.value, fieldLabel: entry.key);
      if (result.isBlocked) {
        return result;
      }
    }
    return const ModerationResult.allowed();
  }
}
