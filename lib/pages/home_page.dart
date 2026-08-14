import 'package:flutter/material.dart';

import '../models/cartao.dart';
import '../models/usuario.dart';
import '../services/calculadora_service.dart';
import '../services/storage_service.dart';
import 'ranking_page.dart';

// Tela principal do app
// StatefulWidget é necessário porque precisamos gerenciar estado (lista de cartões, etc.)
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  // Service que faz os cálculos
  final CalculadoraService _calculadoraService = CalculadoraService();
  final StorageService _storageService = StorageService();

  // Lista de cartões em memória (como se fosse um banco de dados)
  final List<Cartao> _cartoes = [];

  // Config do usuário em memória
  final Usuario _usuario = Usuario();

  // Controle do campo de dia de recebimento
  final TextEditingController _recebimentoController = TextEditingController();

  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    final usuario = await _storageService.carregarUsuario();
    final cartoes = await _storageService.carregarCartoes();
    final jaMostrouDica = await _storageService.jaMostrouDicaPersistencia();

    if (!mounted) return;
    setState(() {
      _usuario.diaRecebimento = usuario.diaRecebimento;
      _recebimentoController.text = usuario.diaRecebimento.toString();
      _cartoes
        ..clear()
        ..addAll(cartoes);
      _carregando = false;
    });

    if (!jaMostrouDica) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await _mostrarDicaPersistencia();
        await _storageService.marcarDicaPersistenciaComoMostrada();
      });
    }
  }

  Future<void> _mostrarDicaPersistencia() async {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dica rápida'),
        content: const Text(
          'Seus cartões ficam salvos no celular.\n\n'
          'Eles podem “sumir” se o app for reinstalado.\n'
          'Obs.: o dia de recebimento e cartões são salvos salvos quando você tocar em CHECK.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Se o usuário “minimiza”/fecha, tentamos persistir o estado atual.
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _persistirTudo();
    }
  }

  Future<void> _persistirTudo() async {
    await _storageService.salvarUsuario(_usuario);
    await _storageService.salvarCartoes(_cartoes);
  }

  @override
  void dispose() {
    // Sempre dispose controllers para evitar memory leaks
    WidgetsBinding.instance.removeObserver(this);
    _recebimentoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('qualCartao'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildRecebimentoSection(),
                    const SizedBox(height: 12),
                    Expanded(child: _buildCartoesSection()),
                    const SizedBox(height: 12),
                    _buildCheckButton(),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _carregando ? null : _mostrarDialogAdicionarCartao,
        icon: const Icon(Icons.add_card),
        label: const Text('Cartão'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  // === WIDGET: Seção de Recebimento ===
  Widget _buildRecebimentoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dia do pagamento do seu Salário',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _recebimentoController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Dia do mês (1-31)',
                prefixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(),
                hintText: 'Ex: 5',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // === WIDGET: Seção de Cartões ===
  Widget _buildCartoesSection() {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Seus Cartões',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Chip(
                  label: Text('${_cartoes.length}'),
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _cartoes.isEmpty
                  ? _buildEmptyState()
                  : _buildCartoesList(),
            ),
          ],
        ),
      ),
    );
  }

  // === WIDGET: Estado vazio (quando não há cartões)
  Widget _buildEmptyState() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.credit_card_off, size: 40, color: Colors.grey[400]),
                  const SizedBox(height: 8),
                  Text(
                    'Nenhum cartão cadastrado',
                    style: TextStyle(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Toque em + Cartão para adicionar',
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // === WIDGET: Lista de cartões
  Widget _buildCartoesList() {
    return ListView.builder(
      itemCount: _cartoes.length,
      itemBuilder: (context, index) {
        final cartao = _cartoes[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Icon(Icons.credit_card, color: Colors.white),
            ),
            title: Text(cartao.nome),
            subtitle: Text(
              'Fechamento: dia ${cartao.diaFechamento} • Vencimento: dia ${cartao.diaVencimento}',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _removerCartao(index),
            ),
          ),
        );
      },
    );
  }

  // === WIDGET: Botão Check ===
  Widget _buildCheckButton() {
    return ElevatedButton.icon(
      onPressed: _cartoes.isEmpty ? null : _calcularMelhorCartao,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      icon: const Icon(Icons.check_circle_outline),
      label: const Text(
        'CHECK',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  // === AÇÃO: Mostrar dialog para adicionar cartão ===
  void _mostrarDialogAdicionarCartao() {
    final nomeController = TextEditingController();
    final fechamentoController = TextEditingController();
    final vencimentoController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adicionar Cartão'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nomeController,
                decoration: const InputDecoration(
                  labelText: 'Nome do cartão',
                  hintText: 'Ex: Nubank, Itaú...',
                  prefixIcon: Icon(Icons.credit_card),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: fechamentoController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Dia de fechamento',
                  hintText: 'Ex: 10',
                  prefixIcon: Icon(Icons.lock_clock),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: vencimentoController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Dia de vencimento',
                  hintText: 'Ex: 17',
                  prefixIcon: Icon(Icons.payment),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              await _adicionarCartao(
                nomeController.text,
                fechamentoController.text,
                vencimentoController.text,
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  // === AÇÃO: Adicionar cartão à lista ===
  Future<void> _adicionarCartao(
    String nome,
    String fechamento,
    String vencimento,
  ) async {
    if (nome.isEmpty || fechamento.isEmpty || vencimento.isEmpty) {
      _mostrarErro('Preencha todos os campos');
      return;
    }

    final diaFechamento = int.tryParse(fechamento);
    final diaVencimento = int.tryParse(vencimento);

    if (diaFechamento == null ||
        diaVencimento == null ||
        diaFechamento < 1 ||
        diaFechamento > 31 ||
        diaVencimento < 1 ||
        diaVencimento > 31) {
      _mostrarErro('Dias devem estar entre 1 e 31');
      return;
    }

    setState(() {
      _cartoes.add(
        Cartao(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          nome: nome,
          diaFechamento: diaFechamento,
          diaVencimento: diaVencimento,
        ),
      );
    });

    await _storageService.salvarCartoes(_cartoes);
  }

  // === AÇÃO: Remover cartão da lista ===
  void _removerCartao(int index) {
    setState(() {
      _cartoes.removeAt(index);
    });

    _storageService.salvarCartoes(_cartoes);
  }

  // === AÇÃO: Calcular ranking e abrir tela dedicada ===
  Future<void> _calcularMelhorCartao() async {
    final diaRecebimento = _validarEAtualizarDiaRecebimento();
    if (diaRecebimento == null) return;

    final ranking = _calculadoraService.calcularRecomendacoes(
      _cartoes,
      DateTime.now(),
      diaRecebimento: diaRecebimento,
    );

    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => RankingPage(recomendacoes: ranking),
      ),
    );
  }

  int? _validarEAtualizarDiaRecebimento() {
    final texto = _recebimentoController.text.trim();
    final dia = int.tryParse(texto);

    if (dia == null || dia < 1 || dia > 31) {
      _mostrarErro('Informe um dia de recebimento válido (1 a 31)');
      return null;
    }

    _usuario.diaRecebimento = dia;
    _storageService.salvarUsuario(_usuario);
    return dia;
  }

  // === UTIL: Mostrar mensagem de erro ===
  void _mostrarErro(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem), backgroundColor: Colors.red),
    );
  }
}
