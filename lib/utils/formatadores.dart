class Formatadores {
  static String somenteDigitos(String texto) =>
      texto.replaceAll(RegExp(r'\D'), '');

  static String cpf(String valor) {
    final d = somenteDigitos(valor);
    if (d.length != 11) return valor;
    return '${d.substring(0, 3)}.${d.substring(3, 6)}.'
        '${d.substring(6, 9)}-${d.substring(9)}';
  }

  static String cnpj(String valor) {
    final d = somenteDigitos(valor);
    if (d.length != 14) return valor;
    return '${d.substring(0, 2)}.${d.substring(2, 5)}.${d.substring(5, 8)}/'
        '${d.substring(8, 12)}-${d.substring(12)}';
  }

  static String cep(String valor) {
    final d = somenteDigitos(valor);
    if (d.length != 8) return valor;
    return '${d.substring(0, 5)}-${d.substring(5)}';
  }

  static String moeda(double valor) => 'R\$ ${moedaSemSimbolo(valor)}';

  static String data(DateTime? data) {
    if (data == null) return '--/--/----';
    String dois(int n) => n.toString().padLeft(2, '0');
    return '${dois(data.day)}/${dois(data.month)}/${data.year}';
  }

  static String dataHora(DateTime? data) {
    if (data == null) return 'data desconhecida';
    String dois(int n) => n.toString().padLeft(2, '0');
    return '${Formatadores.data(data)} às ${dois(data.hour)}:${dois(data.minute)}';
  }

  static String moedaSemSimbolo(double valor) {
    final centavos = (valor * 100).round();
    return _agruparMilhares(centavos ~/ 100) +
        ',${(centavos % 100).toString().padLeft(2, '0')}';
  }

  static String _agruparMilhares(int inteiro) {
    final texto = inteiro.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < texto.length; i++) {
      if (i > 0 && (texto.length - i) % 3 == 0) buffer.write('.');
      buffer.write(texto[i]);
    }
    return buffer.toString();
  }

  static double? parseMoeda(String texto) =>
      double.tryParse(texto.trim().replaceAll('.', '').replaceAll(',', '.'));

  static double? parseDecimal(String texto) =>
      double.tryParse(texto.trim().replaceAll(',', '.'));
}
