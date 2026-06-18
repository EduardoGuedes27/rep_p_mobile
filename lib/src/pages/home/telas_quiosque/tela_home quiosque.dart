// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:rep_p_mobile/src/common/dados.dart';
import 'package:rep_p_mobile/src/common/funcoes_globais.dart';
import 'package:rep_p_mobile/src/model/marcacao.dart';
import 'package:rep_p_mobile/src/repositories/marcacao.dart';
import 'package:rep_p_mobile/src/ui/cores.dart';
import 'package:rep_p_mobile/src/ui/widgets/button.dart';
import 'package:rep_p_mobile/src/ui/widgets/comprovante.dart';
import 'package:rep_p_mobile/src/ui/widgets/digital_clock.dart';
import 'package:rep_p_mobile/src/ui/widgets/edit.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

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

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    myFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: PaletaCores.backgroundWhite,
      child: Column(
        children: [
          ClipPath(
            clipper: OvalBottomBorderClipper2(),
            child: Container(
              height: 500,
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
                  SizedBox(height: 5),
                  EditInforvixCPF(
                    controller: cpfController,
                    titulo: 'CPF',
                    hint: 'Informe seu CPF',
                    focusNode: myFocusNode,
                  ),
                  SizedBox(height: 15),
                  EditInforvixSenha(
                    controller: chaveController,
                    titulo: 'Senha',
                    hint: 'Informe sua senha',
                  ),
                  SizedBox(height: 15),
                  ButtonSecundaryInforvix(
                    titulo: 'Registrar Marcação',
                    funcao: () async {
                      await MarcacaoRepository().registrarMarcacaoCpfSenha(
                          cpf:
                              FuncoesGlobais.somenteNumeros(cpfController.text),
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
                    },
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
