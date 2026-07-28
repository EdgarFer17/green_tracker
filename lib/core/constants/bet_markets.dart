class BetMarkets {
  BetMarkets._();

  static const Map<String, List<String>> _catalog = {
    'Vitória da casa': [
      'casa',
      'mandante',
      'vitoria casa',
      '1',
    ],
    'Empate': [
      'empate',
      'x',
    ],
    'Vitória do visitante': [
      'visitante',
      'fora',
      'vitoria visitante',
      '2',
    ],
    'Casa ou empate': [
      '1x',
      'casa empate',
      'dupla casa',
    ],
    'Visitante ou empate': [
      'x2',
      'visitante empate',
      'dupla visitante',
    ],
    'Casa ou visitante': [
      '12',
      'sem empate',
    ],
    'Empate anula - Casa': [
      'dnb casa',
      'empate anula casa',
      'casa empate anula',
    ],
    'Empate anula - Visitante': [
      'dnb visitante',
      'empate anula visitante',
      'visitante empate anula',
    ],
    'Ambas marcam - Sim': [
      'ambas',
      'ambas sim',
      'btts',
      'btts sim',
      'gol dos dois',
    ],
    'Ambas marcam - Não': [
      'ambas nao',
      'btts nao',
      'um time nao marca',
    ],
    'Mais de 0.5 gols': [
      'over 0.5',
      '+0.5 gols',
    ],
    'Mais de 1.5 gols': [
      'over 1.5',
      '+1.5 gols',
    ],
    'Mais de 2.5 gols': [
      'over 2.5',
      '+2.5 gols',
    ],
    'Mais de 3.5 gols': [
      'over 3.5',
      '+3.5 gols',
    ],
    'Mais de 4.5 gols': [
      'over 4.5',
      '+4.5 gols',
    ],
    'Menos de 0.5 gols': [
      'under 0.5',
      '-0.5 gols',
    ],
    'Menos de 1.5 gols': [
      'under 1.5',
      '-1.5 gols',
    ],
    'Menos de 2.5 gols': [
      'under 2.5',
      '-2.5 gols',
    ],
    'Menos de 3.5 gols': [
      'under 3.5',
      '-3.5 gols',
    ],
    'Menos de 4.5 gols': [
      'under 4.5',
      '-4.5 gols',
    ],
    'Casa mais de 0.5 gols': [
      'casa +0.5 gols',
      'mandante marca',
    ],
    'Casa mais de 1.5 gols': [
      'casa +1.5 gols',
    ],
    'Casa mais de 2.5 gols': [
      'casa +2.5 gols',
    ],
    'Visitante mais de 0.5 gols': [
      'visitante +0.5 gols',
      'fora marca',
    ],
    'Visitante mais de 1.5 gols': [
      'visitante +1.5 gols',
    ],
    'Visitante mais de 2.5 gols': [
      'visitante +2.5 gols',
    ],
    'Mais de 4.5 escanteios': [
      'over 4.5 escanteios',
      '+4.5 cantos',
    ],
    'Mais de 5.5 escanteios': [
      'over 5.5 escanteios',
      '+5.5 cantos',
    ],
    'Mais de 6.5 escanteios': [
      'over 6.5 escanteios',
      '+6.5 cantos',
    ],
    'Mais de 7.5 escanteios': [
      'over 7.5 escanteios',
      '+7.5 cantos',
    ],
    'Mais de 8.5 escanteios': [
      'over 8.5 escanteios',
      '+8.5 cantos',
    ],
    'Mais de 9.5 escanteios': [
      'over 9.5 escanteios',
      '+9.5 cantos',
    ],
    'Mais de 10.5 escanteios': [
      'over 10.5 escanteios',
      '+10.5 cantos',
    ],
    'Casa mais de 2.5 escanteios': [
      'casa +2.5 escanteios',
    ],
    'Casa mais de 3.5 escanteios': [
      'casa +3.5 escanteios',
    ],
    'Casa mais de 4.5 escanteios': [
      'casa +4.5 escanteios',
    ],
    'Casa mais de 5.5 escanteios': [
      'casa +5.5 escanteios',
    ],
    'Visitante mais de 2.5 escanteios': [
      'visitante +2.5 escanteios',
    ],
    'Visitante mais de 3.5 escanteios': [
      'visitante +3.5 escanteios',
    ],
    'Visitante mais de 4.5 escanteios': [
      'visitante +4.5 escanteios',
    ],
    'Visitante mais de 5.5 escanteios': [
      'visitante +5.5 escanteios',
    ],
    'Mais de 2.5 cartões': [
      'over 2.5 cartoes',
      '+2.5 cartoes',
    ],
    'Mais de 3.5 cartões': [
      'over 3.5 cartoes',
      '+3.5 cartoes',
    ],
    'Mais de 4.5 cartões': [
      'over 4.5 cartoes',
      '+4.5 cartoes',
    ],
    'Mais de 5.5 cartões': [
      'over 5.5 cartoes',
      '+5.5 cartoes',
    ],
    'Casa - Handicap +0.5': [
      'casa +0.5',
      'handicap casa +0.5',
    ],
    'Casa - Handicap +1.0': [
      'casa +1',
      'handicap casa +1',
    ],
    'Casa - Handicap +1.5': [
      'casa +1.5',
      'handicap casa +1.5',
    ],
    'Casa - Handicap -0.5': [
      'casa -0.5',
      'handicap casa -0.5',
    ],
    'Casa - Handicap -1.0': [
      'casa -1',
      'handicap casa -1',
    ],
    'Casa - Handicap -1.5': [
      'casa -1.5',
      'handicap casa -1.5',
    ],
    'Visitante - Handicap +0.5': [
      'visitante +0.5',
      'handicap visitante +0.5',
    ],
    'Visitante - Handicap +1.0': [
      'visitante +1',
      'handicap visitante +1',
    ],
    'Visitante - Handicap +1.5': [
      'visitante +1.5',
      'handicap visitante +1.5',
    ],
    'Visitante - Handicap -0.5': [
      'visitante -0.5',
      'handicap visitante -0.5',
    ],
    'Visitante - Handicap -1.0': [
      'visitante -1',
      'handicap visitante -1',
    ],
    'Visitante - Handicap -1.5': [
      'visitante -1.5',
      'handicap visitante -1.5',
    ],
    'Jogador - 1+ chute': [
      'jogador 1 chute',
    ],
    'Jogador - 2+ chutes': [
      'jogador 2 chutes',
    ],
    'Jogador - 3+ chutes': [
      'jogador 3 chutes',
    ],
    'Jogador - 1+ chute no gol': [
      'jogador 1 chute no alvo',
      'jogador 1 finalizacao no gol',
    ],
    'Jogador - 2+ chutes no gol': [
      'jogador 2 chutes no alvo',
      'jogador 2 finalizacoes no gol',
    ],
    'Jogador - Marca a qualquer momento': [
      'jogador marca',
      'artilheiro',
      'gol jogador',
    ],
    'Resultado no intervalo - Casa': [
      'casa intervalo',
      'mandante primeiro tempo',
    ],
    'Resultado no intervalo - Empate': [
      'empate intervalo',
      'empate primeiro tempo',
    ],
    'Resultado no intervalo - Visitante': [
      'visitante intervalo',
      'fora primeiro tempo',
    ],
    'Casa vence algum tempo': [
      'casa vence um tempo',
    ],
    'Visitante vence algum tempo': [
      'visitante vence um tempo',
    ],
    'Casa marca primeiro': [
      'primeiro gol casa',
      'casa primeiro gol',
    ],
    'Visitante marca primeiro': [
      'primeiro gol visitante',
      'visitante primeiro gol',
    ],
  };

  static List<String> get all => _catalog.keys.toList();

  static Iterable<String> search(String text) {
    final query = _normalize(text);

    if (query.isEmpty) {
      return all.take(10);
    }

    return _catalog.entries
        .where((entry) {
          final marketMatches =
              _normalize(entry.key).contains(query);

          final aliasMatches = entry.value.any(
            (alias) => _normalize(alias).contains(query),
          );

          return marketMatches || aliasMatches;
        })
        .map((entry) => entry.key);
  }

  static bool contains(String value) {
    final normalizedValue = _normalize(value);

    return all.any(
      (market) => _normalize(market) == normalizedValue,
    );
  }

  static String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('à', 'a')
        .replaceAll('ã', 'a')
        .replaceAll('â', 'a')
        .replaceAll('é', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ô', 'o')
        .replaceAll('õ', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ç', 'c');
  }
}