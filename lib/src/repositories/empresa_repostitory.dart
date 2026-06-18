import 'package:rep_p_mobile/src/model/empresa.dart';
import 'package:rep_p_mobile/src/service/empresa_api.dart';

class EmpresaRepository {
  Future<void> login({
    required String login,
    required String senha,
  }) async {
    final empresa = LoginEmpresaModel(
      login: login,
      senha: senha,
    );

    try {
      await EmpresaApi().loginEmpresa(empresa);
    } catch (e) {
      print('Erro ao realixar login: $e');
    }
  }
}
