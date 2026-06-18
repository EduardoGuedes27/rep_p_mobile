class LoginEmpresaModel {
  String? login;
  String? senha;

  LoginEmpresaModel({this.login, this.senha});

  LoginEmpresaModel.fromJson(Map<String, dynamic> json) {
    login = json['login'];
    senha = json['senha'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['login'] = this.login;
    data['senha'] = this.senha;
    return data;
  }
}
