import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

void main() => runApp(const FinanceiroApp());

class FinanceiroApp extends StatefulWidget {
  const FinanceiroApp({super.key});

  @override
  State<FinanceiroApp> createState() => _FinanceiroAppState();
}

class _FinanceiroAppState extends State<FinanceiroApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SmartGastos',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.grey.shade50,
        bottomAppBarTheme: const BottomAppBarThemeData(color: Colors.white),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        cardTheme: const CardThemeData(color: Color(0xFF1E1E1E)),
        bottomAppBarTheme: const BottomAppBarThemeData(
          color: Color(0xFF1E1E1E),
        ),
      ),
      themeMode: _themeMode,
      home: HomeFinanceira(toggleTheme: _toggleTheme),
    );
  }
}

class HomeFinanceira extends StatefulWidget {
  final VoidCallback toggleTheme;
  const HomeFinanceira({super.key, required this.toggleTheme});

  @override
  State<HomeFinanceira> createState() => _HomeFinanceiraState();
}

class _HomeFinanceiraState extends State<HomeFinanceira> {
  List<Map<String, dynamic>> _transacoes = [];
  final _tituloController = TextEditingController();
  final _valorController = TextEditingController();
  DateTime _dataSelecionada = DateTime.now();
  String _tipoSelecionado = 'saida';
  String _categoriaSelecionada = 'Outros';
  int _abaAtual = 0;

  final Map<String, IconData> _categorias = {
    'Alimentação': Icons.restaurant,
    'Lazer': Icons.confirmation_number,
    'Transporte': Icons.directions_car,
    'Salário': Icons.payments,
    'Saúde': Icons.medical_services,
    'Outros': Icons.category,
  };

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<Database> _getDatabase() async {
    final path = p.join(await getDatabasesPath(), 'financas.db');
    return openDatabase(
      path,
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE transacoes(id TEXT PRIMARY KEY, titulo TEXT, valor REAL, tipo TEXT, categoria TEXT, data TEXT)',
        );
      },
      version: 1,
    );
  }

  Future<void> _carregarDados() async {
    final db = await _getDatabase();
    final List<Map<String, dynamic>> maps = await db.query(
      'transacoes',
      orderBy: 'data DESC',
    );
    setState(() {
      _transacoes = maps.map((item) {
        var mutableMap = Map<String, dynamic>.from(item);
        mutableMap['data'] = DateTime.parse(item['data']);
        return mutableMap;
      }).toList();
    });
  }

  Future<void> _deletarTransacao(String id) async {
    final db = await _getDatabase();
    await db.delete('transacoes', where: 'id = ?', whereArgs: [id]);
    _carregarDados();
  }

  Future<void> _adicionarTransacao() async {
    final String titulo = _tituloController.text;
    final double? valor = double.tryParse(
      _valorController.text.replaceAll(',', '.'),
    );

    if (titulo.isEmpty || valor == null || valor <= 0) return;

    final novaTr = {
      'id': DateTime.now().toString(),
      'titulo': titulo,
      'valor': valor,
      'tipo': _tipoSelecionado,
      'categoria': _categoriaSelecionada,
      'data': _dataSelecionada.toIso8601String(),
    };

    final db = await _getDatabase();
    await db.insert(
      'transacoes',
      novaTr,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    _tituloController.clear();
    _valorController.clear();
    _dataSelecionada = DateTime.now();
    Navigator.of(context).pop();
    _carregarDados();
  }

  void _abrirFormulario(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            top: 20,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Nova Transação',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChoiceChip(
                    label: const Text('Saída'),
                    selected: _tipoSelecionado == 'saida',
                    onSelected: (val) =>
                        setModalState(() => _tipoSelecionado = 'saida'),
                    selectedColor: isDark
                        ? Colors.red.shade900.withOpacity(0.5)
                        : Colors.red.shade100,
                  ),
                  const SizedBox(width: 10),
                  ChoiceChip(
                    label: const Text('Entrada'),
                    selected: _tipoSelecionado == 'entrada',
                    onSelected: (val) =>
                        setModalState(() => _tipoSelecionado = 'entrada'),
                    selectedColor: isDark
                        ? Colors.green.shade900.withOpacity(0.5)
                        : Colors.green.shade100,
                  ),
                ],
              ),
              TextField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _valorController,
                decoration: const InputDecoration(
                  labelText: 'Valor (R\$)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      "Data: ${DateFormat('dd/MM/yyyy').format(_dataSelecionada)}",
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: const Text("Mudar Data"),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _dataSelecionada,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null)
                        setModalState(() => _dataSelecionada = picked);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Categoria:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              DropdownButton<String>(
                value: _categoriaSelecionada,
                isExpanded: true,
                items: _categorias.keys
                    .map(
                      (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                    )
                    .toList(),
                onChanged: (val) =>
                    setModalState(() => _categoriaSelecionada = val!),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: _adicionarTransacao,
                  child: const Text(
                    'Salvar Transação',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mesAtual = DateTime.now().month;
    final transacoesDoMes = _transacoes
        .where((t) => (t['data'] as DateTime).month == mesAtual)
        .toList();

    double entradas = transacoesDoMes
        .where((t) => t['tipo'] == 'entrada')
        .fold(0, (a, b) => a + b['valor']);
    double saidas = transacoesDoMes
        .where((t) => t['tipo'] == 'saida')
        .fold(0, (a, b) => a + b['valor']);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Widget> abas = [
      _buildAbaHome(entradas, saidas, transacoesDoMes),
      _buildAbaGraficos(transacoesDoMes, isDark),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'SmartGastos',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: 'Alternar Tema',
            onPressed: widget.toggleTheme,
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.05),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: Container(key: ValueKey(_abaAtual), child: abas[_abaAtual]),
      ),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 10.0,
        color: Theme.of(context).bottomAppBarTheme.color,
        elevation: 10,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home_outlined, Icons.home, 'Início', 0),
              const SizedBox(width: 48), // Espaço para o FloatingActionButton
              _buildNavItem(
                Icons.pie_chart_outline,
                Icons.pie_chart,
                'Gráficos',
                1,
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(context),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        child: const Icon(Icons.add, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildNavItem(
    IconData icon,
    IconData activeIcon,
    String label,
    int index,
  ) {
    final isSelected = _abaAtual == index;
    return InkWell(
      onTap: () => setState(() => _abaAtual = index),
      borderRadius: BorderRadius.circular(30),
      // Comportamento focado em dinamismo para o ícone da barra de baixo
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Icon(
                isSelected ? activeIcon : icon,
                key: ValueKey(isSelected),
                color: isSelected ? Colors.deepPurple : Colors.grey.shade400,
                size: isSelected ? 30 : 26,
              ),
            ),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: TextStyle(
                color: isSelected ? Colors.deepPurple : Colors.transparent,
                fontWeight: FontWeight.bold,
                fontSize: isSelected ? 12 : 0,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAbaHome(
    double entradas,
    double saidas,
    List<Map<String, dynamic>> transacoesDoMes,
  ) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Colors.deepPurple, Colors.purpleAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.deepPurple.withOpacity(0.4),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Saldo do Mês',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'R\$ ${(entradas - saidas).toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildResumoValores('Entradas', entradas, Colors.greenAccent),
                  _buildResumoValores('Saídas', saidas, Colors.redAccent),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Transações Recentes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Expanded(
          child: transacoesDoMes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 80,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey.shade800
                            : Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Nenhuma transação neste mês.',
                        style: TextStyle(
                          fontSize: 16,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey.shade500
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(
                    bottom: 80,
                  ), // Espaço para não ficar coberto pela barra inferior
                  itemCount: transacoesDoMes.length,
                  itemBuilder: (ctx, i) {
                    final tr = transacoesDoMes[i];
                    final isEntrada = tr['tipo'] == 'entrada';
                    return Dismissible(
                      key: Key(tr['id']),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        margin: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      onDismissed: (direction) {
                        _deletarTransacao(tr['id']);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Transação apagada!'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Card(
                        margin: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 16,
                        ),
                        elevation: 0,
                        color: Theme.of(context).cardColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? Colors.transparent
                                : Colors.grey.shade200,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          leading: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? (isEntrada
                                        ? Colors.green.shade900.withOpacity(0.3)
                                        : Colors.red.shade900.withOpacity(0.3))
                                  : (isEntrada
                                        ? Colors.green.shade50
                                        : Colors.red.shade50),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _categorias[tr['categoria']] ?? Icons.category,
                              color: isEntrada
                                  ? Colors.green
                                  : Colors.redAccent,
                            ),
                          ),
                          title: Text(
                            tr['titulo'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              DateFormat('dd/MM/yyyy').format(tr['data']),
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${isEntrada ? '+' : '-'} R\$ ${tr['valor'].toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: isEntrada
                                      ? Colors.green
                                      : Colors.redAccent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.grey),
                                onPressed: () {
                                  _deletarTransacao(tr['id']);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Transação apagada!'),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildAbaGraficos(List<Map<String, dynamic>> transacoes, bool isDark) {
    Map<String, double> dados = {};
    for (var tr in transacoes.where((t) => t['tipo'] == 'saida')) {
      dados[tr['categoria']] = (dados[tr['categoria']] ?? 0) + tr['valor'];
    }

    if (dados.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.pie_chart_outline,
              size: 80,
              color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              'Sem gastos para exibir.',
              style: TextStyle(
                fontSize: 18,
                color: isDark ? Colors.grey.shade500 : Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    final double totalS = dados.values.fold(0.0, (a, b) => a + b);
    int index = 0;

    return Column(
      children: [
        const SizedBox(height: 20),
        const Text(
          'Distribuição de Gastos',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
          ),
        ),
        const SizedBox(height: 40),
        Expanded(
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(enabled: true),
              centerSpaceRadius: 60,
              sectionsSpace: 4,
              sections: dados.entries.map((e) {
                // Gera cores baseadas no loop primário do Flutter
                final cor = Colors.primaries[index++ % Colors.primaries.length];
                final percent = (e.value / totalS) * 100;

                return PieChartSectionData(
                  value: e.value,
                  title: '${percent.toStringAsFixed(1)}%',
                  radius: 70,
                  color: cor,
                  titleStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  badgeWidget: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 4),
                      ],
                    ),
                    child: Icon(
                      _categorias[e.key] ?? Icons.category,
                      size: 18,
                      color: cor,
                    ),
                  ),
                  badgePositionPercentageOffset: 1.15,
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 20),
        // Caixinha elegante de Legendas
        Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black26 : Colors.grey.shade200,
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            children: dados.entries.map((e) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _categorias[e.key] ?? Icons.category,
                          color: Colors.grey.shade600,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          e.key,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'R\$ ${e.value.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 80), // Espaço para não bater na barra de baixo
      ],
    );
  }

  Widget _buildResumoValores(String titulo, double valor, Color cor) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            titulo == 'Entradas' ? Icons.arrow_upward : Icons.arrow_downward,
            color: cor,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            Text(
              'R\$ ${valor.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
