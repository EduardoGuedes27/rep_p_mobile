// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rep_p_mobile/src/common/dados.dart';
import 'package:rep_p_mobile/src/common/funcoes_globais.dart';
import 'package:rep_p_mobile/src/model/marcacao.dart';
import 'package:rep_p_mobile/src/repositories/marcacao.dart';
import 'package:rep_p_mobile/src/ui/cores.dart';
import 'package:rep_p_mobile/src/ui/fonts.dart';
import 'package:rep_p_mobile/src/ui/widgets/button.dart';
import 'package:rep_p_mobile/src/ui/widgets/comprovante.dart';
import 'package:rep_p_mobile/src/ui/widgets/digital_clock.dart';
import 'package:rep_p_mobile/src/ui/widgets/edit.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import 'package:dio/dio.dart';

class TelaRegistrarMarcacaoQuiosque extends StatefulWidget {
  const TelaRegistrarMarcacaoQuiosque({super.key});

  @override
  State<TelaRegistrarMarcacaoQuiosque> createState() =>
      _TelaRegistrarMarcacaoQuiosqueState();
}

class _TelaRegistrarMarcacaoQuiosqueState
    extends State<TelaRegistrarMarcacaoQuiosque> {
  List<GetMarcacoesModel> marcacoes = [];
  final FocusNode myFocusNode = FocusNode();

  TextEditingController cpfController = TextEditingController();
  TextEditingController chaveController = TextEditingController();

  File? _foto;
  bool _enviando = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _tirarFoto() async {
    try {
      print('Inicio da função');
      final XFile? imagem = await _picker.pickImage(source: ImageSource.camera);

      if (imagem != null) {
        setState(() {
          _foto = File(imagem.path);
        });

        print('Imagem tirada e carregada');

        await _enviarFoto(_foto!);

        print('Imagem tirada e carregada');
      }
    } catch (e) {
      print("Erro ao tirar foto: $e");
    }
  }

  Future<void> _enviarFoto(File foto) async {
    setState(() => _enviando = true);

    const String url = "${DadosGlobais.baseUrl}/marcacao/facial";

    try {
      var dio = Dio();

      var formData = FormData.fromMap({
        "foto": await MultipartFile.fromFile(foto.path, filename: "foto.jpg"),
      });

      var response = await dio.post(url,
          data: formData,
          options: Options(headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer ${DadosGlobais.token}",
          }));

      if (response.statusCode == 200) {
        final responseBody = response.data;

        nomeFuncionarioModoQuiosque = responseBody['funcionario'];
        dataModoQuiosque =
            FuncoesGlobais.formatarDataYYYYMMDD(responseBody['data']);

        dataModoQuiosque = '${dataModoQuiosque}T03:00:00.000Z';
        horaModoQuiosque = responseBody['hora'] ?? '';

        DadosGlobais.marcacaoRegistrada = true;
        setState(() {
          marcacoes.add(GetMarcacoesModel(
              data: dataModoQuiosque, hora: '${nomeFuncionarioModoQuiosque}'));
        });
        showTopSnackBar(
          Overlay.of(context),
          CustomSnackBar.success(
            message: "Marcação realizada com sucesso",
          ),
        );
      } else {
        showTopSnackBar(
          Overlay.of(context),
          CustomSnackBar.error(
            message: "Usuario não Identificado",
          ),
        );
      }
    } catch (e) {
      showTopSnackBar(
        Overlay.of(context),
        CustomSnackBar.error(
          message: "Falha Ao Realizar marcação",
        ),
      );
    } finally {
      setState(() => _enviando = false);
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    myFocusNode.dispose();
    super.dispose();
  }

  Future<void> _dialogBuilder(BuildContext context) {
    return showDialog<void>(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Column(
            children: [
              Text(
                'Registrar Marcação',
                style: Fonts.textStyleTituloEdit,
              ),
              SizedBox(height: 20),
              EditInforvixCPF(
                controller: cpfController,
                titulo: 'CPF',
                hint: 'informe seu CPF',
              ),
              SizedBox(height: 20),
              EditInforvixSenha(
                controller: chaveController,
                titulo: 'Senha',
                hint: 'informe seu CPF',
              ),
              SizedBox(height: 50),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ButtonIconInforvix(
                      color: Colors.redAccent,
                      icon: Icon(
                        Icons.cancel_outlined,
                        color: Colors.white,
                        size: 35,
                      ),
                      funcao: () async {
                        Navigator.of(context).pop();
                      }),
                  ButtonIconInforvix(
                      color: PaletaCores.backgroundBlue,
                      icon: Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 35,
                      ),
                      funcao: () async {
                        await MarcacaoRepository().registrarMarcacaoCpfSenha(
                            cpf: FuncoesGlobais.somenteNumeros(
                                cpfController.text),
                            senha: chaveController.text);

                        if (DadosGlobais.marcacaoRegistrada) {
                          showTopSnackBar(
                            Overlay.of(context),
                            CustomSnackBar.success(
                              message: "Marcação registrada com sucesso",
                            ),
                          );

                          setState(() {
                            marcacoes.add(GetMarcacoesModel(
                                data: dataModoQuiosque,
                                hora:
                                    '$nomeFuncionarioModoQuiosque - $horaModoQuiosque'));
                          });
                          DadosGlobais.marcacaoRegistrada = false;
                          Navigator.of(context).pop();
                        } else {
                          showTopSnackBar(
                            Overlay.of(context),
                            CustomSnackBar.error(
                              message: "Ocorreu um erro ao registrar marcação",
                            ),
                          );
                        }
                        cpfController.clear();
                        chaveController.clear();
                        myFocusNode.requestFocus();
                      }),
                ],
              )
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return !_enviando
        ? Container(
            color: PaletaCores.backgroundWhite,
            child: Column(
              children: [
                ClipPath(
                  clipper: OvalBottomBorderClipper2(),
                  child: Container(
                    height: 300,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: PaletaCores.backgroundBlue,
                    ),
                    child: Column(
                      children: [
                        Container(
                          height: 10,
                        ),
                        AnalogClockInforvix(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ButtonIconInforvix(
                              icon: Icon(
                                Icons.email_outlined,
                                size: 50,
                              ),
                              funcao: () async {
                                _dialogBuilder(context);
                              },
                            ),
                            SizedBox(width: 30),
                            ButtonIconInforvix(
                              icon: Icon(
                                Icons.face,
                                size: 50,
                              ),
                              funcao: () async {
                                _tirarFoto();
                              },
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    physics: BouncingScrollPhysics(),
                    itemCount: marcacoes.length,
                    itemBuilder: (context, index) {
                      return ComprovanteWidgetQuiosque(
                          titulo: marcacoes[index].hora!,
                          subTitulo: marcacoes[index].data!);
                    },
                  ),
                ),
              ],
            ),
          )
        : Center(
            child: CircularProgressIndicator(),
          );
  }
}

class OvalBottomBorderClipper2 extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, 0);
    path.lineTo(0, size.height - 20);
    path.quadraticBezierTo(
        size.width / 4, size.height, size.width / 2, size.height);
    path.quadraticBezierTo(
        size.width - size.width / 4, size.height, size.width, size.height - 20);
    path.lineTo(size.width, 0);
    path.lineTo(0, 0);
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) {
    return true;
  }
}

class RelogioPonteiros extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2;
    final center = Offset(radius, radius);
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2;

    // Calcular ângulos dos ponteiros (exemplo simplificado)
    final hora = DateTime.now().hour % 12;
    final minuto = DateTime.now().minute;
    final anguloHora = (hora + minuto / 60) * 30 * pi / 180;
    final anguloMinuto = minuto * 6 * pi / 180;

    // Desenhar ponteiro da hora
    canvas.drawLine(
      center,
      Offset(center.dx + radius * 0.5 * cos(anguloHora),
          center.dy + radius * 0.5 * sin(anguloHora)),
      paint,
    );

    // Desenhar ponteiro do minuto
    canvas.drawLine(
      center,
      Offset(center.dx + radius * 0.8 * cos(anguloMinuto),
          center.dy + radius * 0.8 * sin(anguloMinuto)),
      paint,
    );
  }

  @override
  bool shouldRepaint(RelogioPonteiros oldDelegate) =>
      true; // Redesenhar a cada atualização
}
