import 'package:flutter/services.dart';

import 'formatadores.dart';

class Mascaras {
  static final cpf = MascaraFormatter('###.###.###-##');
  static final cnpj = MascaraFormatter('##.###.###/####-##');
  static final cep = MascaraFormatter('#####-###');
  static final telefone = TelefoneFormatter();
  static final moeda = MoedaFormatter();
}

class MascaraFormatter extends TextInputFormatter {
  final String mascara;
  late final int maxDigitos = '#'.allMatches(mascara).length;

  MascaraFormatter(this.mascara);

  String aplicar(String texto) {
    var digitos = Formatadores.somenteDigitos(texto);
    if (digitos.length > maxDigitos) digitos = digitos.substring(0, maxDigitos);

    final buffer = StringBuffer();
    var i = 0;
    for (final caractere in mascara.split('')) {
      if (i >= digitos.length) break;
      if (caractere == '#') {
        buffer.write(digitos[i++]);
      } else {
        buffer.write(caractere);
      }
    }
    return buffer.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final texto = aplicar(newValue.text);
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}

class TelefoneFormatter extends TextInputFormatter {
  static final _fixo = MascaraFormatter('(##) ####-####');
  static final _celular = MascaraFormatter('(##) #####-####');

  String aplicar(String texto) {
    final digitos = Formatadores.somenteDigitos(texto);
    return digitos.length <= 10
        ? _fixo.aplicar(digitos)
        : _celular.aplicar(digitos);
  }

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final texto = aplicar(newValue.text);
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}

class MoedaFormatter extends TextInputFormatter {
  static const _maxDigitos = 12;

  String aplicar(String texto) {
    var digitos = Formatadores.somenteDigitos(texto);
    if (digitos.isEmpty) return '';
    if (digitos.length > _maxDigitos) {
      digitos = digitos.substring(0, _maxDigitos);
    }
    return Formatadores.moedaSemSimbolo(int.parse(digitos) / 100);
  }

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final texto = aplicar(newValue.text);
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}
