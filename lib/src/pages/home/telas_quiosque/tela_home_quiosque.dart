// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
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
import 'dart:async';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:rep_p_mobile/src/ui/face_mask.dart';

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

  bool _enviando = false;

  String? _ultimoNome;
  String? _ultimaHora;
  String? _ultimaData;

  Future<void> _abrirCameraDialog(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: EdgeInsets.all(16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: SizedBox(
            height: 400,
            width: 300,
            child: CameraDialog(
              onFotoCapturada: (foto) async {
                Navigator.of(context).pop(); // Fecha o dialog
                await _enviarFoto(foto); // Envia a foto
              },
            ),
          ),
        );
      },
    );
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
        final dataOriginalAPI = responseBody['data'] as String;

        nomeFuncionarioModoQuiosque = responseBody['funcionario'];
        dataBrutaModoQuisque = dataOriginalAPI;

        // dataModoQuiosque =
        //     FuncoesGlobais.formatarDataYYYYMMDD(responseBody['data']);

        //dataModoQuiosque = '${dataModoQuiosque}T03:00:00.000Z';
        horaModoQuiosque = responseBody['hora'] ?? '';
        dataModoQuiosque = responseBody['data'] ?? '';

        DadosGlobais.marcacaoRegistrada = true;
        setState(() {
          _ultimoNome = nomeFuncionarioModoQuiosque;
          _ultimaHora = horaModoQuiosque;
          _ultimaData = dataOriginalAPI;

          marcacoes.insert(
            0,
            GetMarcacoesModel(
              data: dataOriginalAPI,
              hora: '$horaModoQuiosque',
            ),
          );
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
                hint: 'informe sua senha',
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
                            _ultimoNome = nomeFuncionarioModoQuiosque;
                            _ultimaHora = horaModoQuiosque;
                            _ultimaData =
                                dataBrutaModoQuisque; //dataModoQuiosque;

                            marcacoes.insert(
                              0,
                              GetMarcacoesModel(
                                funcionario: nomeFuncionarioModoQuiosque,
                                data: dataBrutaModoQuisque, //dataModoQuiosque,
                                hora: '$horaModoQuiosque',
                              ),
                            );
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
                    child: Stack(children: [
                      Positioned(
                        top: 12,
                        left: 16,
                        child: Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white, //.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Image.asset(
                            'assets/images/logo_inforvix.png',
                            height: 50,
                            width: 50,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      Column(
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
                                  Icons.keyboard,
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
                                  _abrirCameraDialog(context);
                                },
                              ),
                            ],
                          )
                        ],
                      ),
                    ]),
                  ),
                ),
                // if(_ultimoNome != null)
                //   ComprovanteWidgetQuiosque(

                //     titulo: _ultimaHora ?? '',
                //     subTitulo: _ultimaData ?? '',
                //     nomeFuncionario: _ultimoNome,
                //     destaque: true,
                //   ),
                Expanded(
                  child: ListView.builder(
                    physics: BouncingScrollPhysics(),
                    itemCount: marcacoes.length,
                    itemBuilder: (context, index) {
                      return ComprovanteWidgetQuiosque(
                        nomeFuncionario: marcacoes[index].funcionario,
                        titulo: marcacoes[index].hora!,
                        subTitulo: marcacoes[index].data!,
                      );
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

class CameraDialog extends StatefulWidget {
  final Function(File foto) onFotoCapturada;

  const CameraDialog({super.key, required this.onFotoCapturada});

  @override
  State<CameraDialog> createState() => _CameraDialogState();
}

class _CameraDialogState extends State<CameraDialog>
    with SingleTickerProviderStateMixin {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  bool _isCapturing = false;
  bool _showProcessing = false;
  bool _cameraReady = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();

      final frontCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _controller = CameraController(frontCamera, ResolutionPreset.medium);
      _initializeControllerFuture = _controller!.initialize();

      await _initializeControllerFuture;

      // Marca como pronta (ativa fade-in do preview)
      if (mounted) {
        setState(() {
          _cameraReady = true;
        });
      }

      Future.delayed(const Duration(seconds: 3), () async {
        await _tirarFoto();
      });
    } catch (e) {
      print("Erro ao inicializar câmera: $e");
    }
  }

  Future<void> _tirarFoto() async {
    if (_isCapturing ||
        _controller == null ||
        !_controller!.value.isInitialized) return;

    setState(() => _isCapturing = true);

    try {
      final foto = await _controller!.takePicture();

      final dir = await getTemporaryDirectory();
      final filePath = path.join(dir.path, "foto_${DateTime.now()}.jpg");
      final savedFile = await File(foto.path).copy(filePath);

      setState(() {
        _showProcessing = true;
      });

      // Chama callback para enviar a foto
      widget.onFotoCapturada(savedFile);

      // Mantém a câmera visível por 3 segundos a mais
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) Navigator.of(context).pop();
      });
    } catch (e) {
      print("Erro ao capturar foto: $e");
    } finally {
      setState(() => _isCapturing = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: !_cameraReady
          ? Container(
              key: const ValueKey("loading"),
              color: Colors.white, // <== fundo branco ao invés de preto
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.camera_alt, color: Colors.grey, size: 60),
                    SizedBox(height: 16),
                    Text(
                      "Inicializando câmera...",
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                    SizedBox(height: 16),
                    CircularProgressIndicator(color: Colors.grey),
                  ],
                ),
              ),
            )
          : Stack(
              key: const ValueKey("camera"),
              alignment: Alignment.center,
              children: [
                // Suave fade-in no CameraPreview

                AnimatedOpacity(
                  opacity: _cameraReady ? 1 : 0,
                  duration: const Duration(milliseconds: 500),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CameraPreview(_controller!),
                  ),
                ),

                // Máscara oval de rosto
                FaceCircleMask(
                  width: 300,
                  height: 400,
                  circleRadius: 100,
                ),

                //Indicadores de captura/processamento
                if (_isCapturing || _showProcessing)
                  Positioned(
                    bottom: 16,
                    child: Column(
                      children: [
                        _showProcessing
                            ? const Icon(Icons.check_circle,
                                color: Colors.greenAccent, size: 40)
                            : const CircularProgressIndicator(
                                color: Colors.white),
                        const SizedBox(height: 8),
                        Text(
                          _showProcessing ? "Processando..." : "Capturando...",
                          style: const TextStyle(
                              color: Colors.white, fontSize: 22),
                        ),
                      ],
                    ),
                  )
                else
                  Text(
                    "Aguarde...",
                    style: const TextStyle(color: Colors.white, fontSize: 22),
                  ),
              ],
            ),
    );
  }
}
