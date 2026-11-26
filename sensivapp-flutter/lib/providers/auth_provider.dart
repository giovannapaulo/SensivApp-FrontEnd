import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  Usuario? _usuario;
  bool _carregando = false;
  bool _inicializado = false;
  String? _erro;

  Usuario? get usuario => _usuario;
  bool get carregando => _carregando;
  bool get inicializado => _inicializado;
  String? get erro => _erro;
  bool get autenticado => _usuario != null;

  void _atualizarCarregamento(bool valor) {
    _carregando = valor;
    notifyListeners();
  }

  Future<void> verificarLogin() async {
    try {
      _usuario = await AuthService.obterUsuario();
    } catch (_) {
      _usuario = null;
    } finally {
      _inicializado = true;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String senha,
  }) async {
    _atualizarCarregamento(true);
    _erro = null;

    try {
      final resposta = await AuthService.login(email, senha);
      _usuario = resposta['usuario'] as Usuario;

      _carregando = false;
      notifyListeners();
      return true;
    } catch (e) {
      _erro = e.toString().replaceFirst('Exception: ', '');
      _carregando = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> cadastro({
    required String nome,
    required String email,
    required String senha,
    DateTime? dataNascimento,
  }) async {
    _atualizarCarregamento(true);
    _erro = null;

    try {
      String? dataFormatada;

      if (dataNascimento != null) {
        final ano = dataNascimento.year.toString().padLeft(4, '0');
        final mes = dataNascimento.month.toString().padLeft(2, '0');
        final dia = dataNascimento.day.toString().padLeft(2, '0');
        dataFormatada = '$ano-$mes-$dia';
      }

      await AuthService.cadastro(
        nome: nome,
        email: email,
        senha: senha,
        dataNascimento: dataFormatada,
      );

      _carregando = false;
      notifyListeners();
      return true;
    } catch (e) {
      _erro = e.toString().replaceFirst('Exception: ', '');
      _carregando = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> atualizarFotoPerfil({
    required Uint8List imagem,
    required String extensao,
  }) async {
    if (_usuario == null) {
      throw Exception('Usuário não encontrado.');
    }

    _atualizarCarregamento(true);

    try {
      final usuarioAtualizado = await AuthService.atualizarFotoPerfil(
        imagem: imagem,
        idUsuario: _usuario!.idUsuario,
        extensao: extensao,
      );

      _usuario = usuarioAtualizado;
      _erro = null;
    } catch (e) {
      _erro = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      await AuthService.logout();
    } finally {
      _usuario = null;
      _erro = null;
      notifyListeners();
    }
  }

  void limparErro() {
    _erro = null;
    notifyListeners();
  }
}