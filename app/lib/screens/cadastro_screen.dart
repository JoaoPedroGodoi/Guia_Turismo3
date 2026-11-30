import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../controllers/gps_controller.dart';
import '../controllers/lugar_controller.dart';

class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _form = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _descricao = TextEditingController();
  final _picker = ImagePicker();
  Uint8List? _foto;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    // Já tenta pegar a localização ao abrir a tela.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<GpsController>().buscarLocal();
    });
  }

  @override
  void dispose() {
    _nome.dispose();
    _descricao.dispose();
    super.dispose();
  }

  void _aviso(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _escolherFoto(ImageSource origem) async {
    try {
      final f = await _picker.pickImage(
        source: origem,
        imageQuality: 70,
        maxWidth: 1280,
      );
      if (f == null) return;
      final bytes = await f.readAsBytes();
      if (mounted) setState(() => _foto = bytes);
    } catch (_) {
      if (mounted) _aviso('Não foi possível abrir a câmera/galeria.');
    }
  }

  Future<void> _salvar() async {
    if (_salvando || !_form.currentState!.validate()) return;
    final gps = context.read<GpsController>();
    if (_foto == null) return _aviso('Escolha uma foto.');
    if (gps.atual == null) return _aviso('Aguardando a localização.');

    setState(() => _salvando = true);
    final ok = await context.read<LugarController>().adicionar(
          nome: _nome.text.trim(),
          descricao: _descricao.text.trim(),
          foto: _foto!,
          posicao: gps.atual!,
        );
    if (!mounted) return; // a tela pode ter sido fechada durante o await
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => _salvando = false);
      _aviso(context.read<LugarController>().erro);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gps = context.watch<GpsController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Novo local')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nome,
                decoration: const InputDecoration(labelText: 'Nome do local'),
                stylusHandwritingEnabled: false,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
              ),
              TextFormField(
                controller: _descricao,
                decoration: const InputDecoration(labelText: 'Descrição'),
                maxLines: 3,
                stylusHandwritingEnabled: false, // remove o ícone de lápis do Android
              ),
              const SizedBox(height: 16),
              if (_foto != null)
                Image.memory(
                  _foto!,
                  height: 200,
                  fit: BoxFit.cover,
                  cacheWidth: 800,
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton.icon(
                    onPressed: () => _escolherFoto(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Câmera'),
                  ),
                  TextButton.icon(
                    onPressed: () => _escolherFoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo),
                    label: const Text('Galeria'),
                  ),
                ],
              ),
              ListTile(
                leading: gps.carregando
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.location_on),
                title: Text(
                  gps.atual != null
                      ? '${gps.atual!.latitude.toStringAsFixed(5)}, '
                          '${gps.atual!.longitude.toStringAsFixed(5)}'
                      : (gps.erro.isEmpty ? 'Buscando localização...' : gps.erro),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: gps.buscarLocal,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _salvando ? null : _salvar,
                child: _salvando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
