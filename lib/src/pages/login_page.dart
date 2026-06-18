// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables
import 'package:flutter/material.dart';
import 'package:rep_p_mobile/src/common/dados.dart';
import 'package:rep_p_mobile/src/common/funcoes_globais.dart';
import 'package:rep_p_mobile/src/pages/home/home_page_quiosque.dart';
import 'package:rep_p_mobile/src/repositories/empresa_repostitory.dart';
import 'package:rep_p_mobile/src/repositories/funcionarios_repository.dart';
import 'package:rep_p_mobile/src/pages/home/home_page.dart';
import 'package:rep_p_mobile/src/ui/cores.dart';
import 'package:rep_p_mobile/src/ui/fonts.dart';
import 'package:rep_p_mobile/src/ui/widgets/button.dart';
import 'package:rep_p_mobile/src/ui/widgets/edit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController loginController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  final FocusNode loginFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    _carregarLoginSalvo();
    _carregarModoOperacao();
  }

  Future<void> _carregarLoginSalvo() async {
    final prefs = await SharedPreferences.getInstance();
    String? cpfSalvo = prefs.getString('login');
    if (cpfSalvo != null) {
      setState(() {
        loginController.text = cpfSalvo;
      });
    }
  }

  Future<void> _carregarModoOperacao() async {
    final prefs = await SharedPreferences.getInstance();
    DadosGlobais.modoQuiosque = prefs.getBool('modoOperacao') ?? false;

    setState(() {});
  }

  Future<void> _salvarLogin(String login) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('login', login);
  }

  Future<void> _salvarModoOperacao() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('modoOperacao', DadosGlobais.modoQuiosque);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 230,
              color: PaletaCores.backgroundBlue,
              child: Image.asset(
                'assets/images/logo_pontovix.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          Column(
            children: [
              SizedBox(height: 180),
              Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height - 180,
                decoration: BoxDecoration(
                  color: PaletaCores.backgroundWhite,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(60),
                  ),
                ),
                child: Column(
                  children: [
                    SizedBox(height: 30),
                    DadosGlobais.modoQuiosque
                        ? EditInforvixCNPJ(
                            controller: loginController,
                            titulo: 'CNPJ',
                            hint: 'Informe o CNPJ',
                          )
                        : EditInforvixCPF(
                            controller: loginController,
                            titulo: 'CPF',
                            hint: 'Informe seu CPF',
                          ),
                    SizedBox(height: 40),
                    EditInforvixSenha(
                      controller: passwordController,
                      titulo: 'Senha',
                      hint: 'Informe sua senha',
                      onFieldSubmitted: () async {
                        if (loginController.text.isEmpty ||
                            passwordController.text.isEmpty) {
                          showTopSnackBar(
                            Overlay.of(context),
                            CustomSnackBar.error(
                              message: "Preencha todos os campos",
                            ),
                          );
                          return;
                        }

                        if (DadosGlobais.modoQuiosque) {
                          await EmpresaRepository().login(
                            login: FuncoesGlobais.somenteNumeros(
                                loginController.text),
                            senha: passwordController.text,
                          );
                        } else {
                          await FuncionarioRepository().login(
                            cpf: FuncoesGlobais.somenteNumeros(
                                loginController.text),
                            senha: passwordController.text,
                          );
                        }

                        if (DadosGlobais.token != '') {
                          await _salvarLogin(loginController.text);

                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) {
                                return DadosGlobais.modoQuiosque
                                    ? HomePageQuiosque()
                                    : HomePage();
                              },
                            ),
                          );
                        } else {
                          showTopSnackBar(
                            Overlay.of(context),
                            CustomSnackBar.error(
                              message: "Usuario ou senha invalidos",
                            ),
                          );
                        }
                      },
                    ),
                    SizedBox(height: 20),
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: MediaQuery.sizeOf(context).width * 0.075),
                      child: Row(
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Modo Quiosque',
                                style: Fonts.textStyleTituloEdit,
                              ),
                              SizedBox(height: 05),
                              Switch(
                                value: DadosGlobais.modoQuiosque,
                                activeColor: PaletaCores.backgroundBlue,
                                padding: EdgeInsets.all(1),
                                onChanged: (bool valor) async {
                                  setState(() {
                                    DadosGlobais.modoQuiosque = valor;
                                  });
                                  loginController.clear();
                                  passwordController.clear();
                                  await _salvarModoOperacao();
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Spacer(),
                    ButtonPrimaryInforvix(
                      titulo: 'Entrar',
                      funcao: () async {
                        if (loginController.text.isEmpty ||
                            passwordController.text.isEmpty) {
                          showTopSnackBar(
                            Overlay.of(context),
                            CustomSnackBar.error(
                              message: "Preencha todos os campos",
                            ),
                          );
                          return;
                        }

                        if (DadosGlobais.modoQuiosque) {
                          await EmpresaRepository().login(
                            login: FuncoesGlobais.somenteNumeros(
                                loginController.text),
                            senha: passwordController.text,
                          );
                        } else {
                          await FuncionarioRepository().login(
                            cpf: FuncoesGlobais.somenteNumeros(
                                loginController.text),
                            senha: passwordController.text,
                          );
                        }

                        if (DadosGlobais.token != '') {
                          await _salvarLogin(loginController.text);

                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) {
                                return DadosGlobais.modoQuiosque
                                    ? HomePageQuiosque()
                                    : HomePage();
                              },
                            ),
                          );
                        } else {
                          showTopSnackBar(
                            Overlay.of(context),
                            CustomSnackBar.error(
                              message: "Usuario ou senha invalidos",
                            ),
                          );
                        }
                      },
                    ),
                    SizedBox(height: 20),
                    SizedBox(
                      height: 60,
                      width: double.infinity,
                      child: Row(
                        children: [
                          Spacer(),
                          Container(
                            height: 60,
                            width: 60,
                            decoration: BoxDecoration(
                              color: PaletaCores.backgroundWhiteSolid,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(20),
                              ),
                            ),
                            child: Center(
                              child: Image.asset(
                                  'assets/images/logo_inforvix.png'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
