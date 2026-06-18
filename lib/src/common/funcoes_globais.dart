import 'package:intl/intl.dart';

class FuncoesGlobais {
  static formatarDataYYYYMMDD(String dataOriginal) {
    DateFormat formatadorOriginal = DateFormat("dd/MM/yyyy");
    DateTime dataConvertida = formatadorOriginal.parse(dataOriginal);

    DateFormat formatadorNovo = DateFormat("dd-MM-yyyy");
    String dataFormatada = formatadorNovo.format(dataConvertida);
    return dataFormatada;
  }


  static String formatarDataExibicao(String dataOriginal) {
    try {
      final clean = dataOriginal.split('T').first;
      
      DateFormat formatadorOriginal = DateFormat("MM/dd/yyyy");
      DateTime dataConvertida = formatadorOriginal.parse(clean);

      DateFormat formatadorNovo = DateFormat("dd 'de' MMMM 'de' yyyy", 'pt_BR');
      return formatadorNovo.format(dataConvertida);
    } catch (e) {
      return dataOriginal;
    }
  }

  static String formatarHora(String horaOriginal) {
  try {
    return horaOriginal.substring(0, 5);
  } catch (e) {
    return horaOriginal;
  }
}

  static String somenteNumeros(String input) {
    return input.replaceAll(RegExp(r'[^0-9]'), '');
  }
}
