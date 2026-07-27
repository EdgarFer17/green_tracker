enum BetStatus {
  pending,   // Pendente (aguardando jogo)
  green,     // Green (Ganhou a odd total)
  red,       // Red (Perdeu a aposta inteira)
  cashout,   // Cash Out (Encerramento antecipado com valor customizado)
  cancelled, // Cancelada / Reembolsada (Retorno do valor exato da stake)
}