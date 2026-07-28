class Competitions {
  Competitions._();

  static const List<String> all = [
    // Brasil
    'Brasileirão Série A',
    'Brasileirão Série B',
    'Brasileirão Série C',
    'Brasileirão Série D',
    'Copa do Brasil',
    'Supercopa do Brasil',
    'Copa do Nordeste',
    'Campeonato Paulista',
    'Campeonato Carioca',
    'Campeonato Mineiro',
    'Campeonato Gaúcho',

    // América do Sul
    'Copa Libertadores',
    'Copa Sul-Americana',
    'Campeonato Argentino',
    'Campeonato Uruguaio',
    'Campeonato Chileno',
    'Campeonato Colombiano',

    // Europa
    'Champions League',
    'Europa League',
    'Conference League',
    'Premier League',
    'Championship',
    'La Liga',
    'Serie A Italiana',
    'Bundesliga',
    'Ligue 1',
    'Eredivisie',
    'Primeira Liga',
    'Liga Belga',
    'Superliga Dinamarquesa',
    'Campeonato Sueco',
    'Campeonato Norueguês',

    // América do Norte
    'MLS',
    'Liga MX',

    // Seleções
    'Copa do Mundo',
    'Eliminatórias da Copa',
    'Eurocopa',
    'Copa América',
    'Liga das Nações',

    // Outros esportes
    'NBA',
    'NBB',
  ];

  static Iterable<String> search(String text) {
    final query = _normalize(text);

    if (query.isEmpty) {
      return all.take(10);
    }

    return all.where(
      (competition) => _normalize(competition).contains(query),
    );
  }

  static bool contains(String value) {
    final normalizedValue = _normalize(value);

    return all.any(
      (competition) =>
          _normalize(competition) == normalizedValue,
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