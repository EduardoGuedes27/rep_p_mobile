class GetMarcacoesModel {
  String? nsr;
  String? cpf;
  String? data;
  String? hora;
  String? cnpj;
  String? inpi_codigo;
  String? funcionario;

  GetMarcacoesModel({
    this.nsr,
    this.cpf,
    this.data,
    this.hora,
    this.cnpj,
    this.inpi_codigo,
    this.funcionario
  });

  GetMarcacoesModel.fromJson(Map<String, dynamic> json) {
    nsr = json['nsr'];
    cpf = json['cpf'];
    data = json['data'];
    hora = json['hora'];
    cnpj = json['cnpj'];
    inpi_codigo = json['inpi_codigo'];
    funcionario = json['funcionario'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['nsr'] = this.nsr;
    data['cpf'] = this.cpf;
    data['data'] = this.data;
    data['hora'] = this.hora;
    data['cnpj'] = this.cnpj;
    data['inpi_codigo'] = this.inpi_codigo;
    return data;
  }
}
