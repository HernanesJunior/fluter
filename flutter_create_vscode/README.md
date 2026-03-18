# SmartGastos 💰

**SmartGastos** é um aplicativo de controle financeiro local e intuitivo, desenvolvido em Flutter. O aplicativo ajuda você a gerenciar suas receitas e despesas diárias, além de fornecer uma visão geral clara de sua saúde financeira através de gráficos interativos.

## 🚀 Funcionalidades

*   **Controle de Transações:** Adicione entradas e saídas de forma fácil e rápida.
*   **Categorização:** Classifique seus gastos (Alimentação, Lazer, Transporte, etc.) para identificar para onde vai seu dinheiro.
*   **Gráficos Dinâmicos:** Visualize suas despesas através de gráficos de pizza interativos (`fl_chart`).
*   **Armazenamento Local:** Seus dados são salvos com segurança diretamente no seu dispositivo usando `sqflite`. Nenhuma conta ou conexão com a internet é necessária.
*   **Modo Claro e Escuro:** Personalize a aparência do app alternando entre o tema claro e escuro.

## 🛠 Tecnologias e Pacotes Utilizados

Este projeto utiliza os seguintes pacotes para fornecer a melhor experiência possível:

*   [Flutter](https://flutter.dev/): SDK UI para construção de aplicativos nativos.
*   [sqflite](https://pub.dev/packages/sqflite): Para persistência de dados em banco local (SQLite).
*   [fl_chart](https://pub.dev/packages/fl_chart): Para renderização dos gráficos interativos.
*   [intl](https://pub.dev/packages/intl): Para formatação de datas e moedas padrão brasileiro.
*   [path](https://pub.dev/packages/path): Para lidar com os caminhos dos diretórios de banco de dados.

## 📱 Capturas de Tela / Interface

A interface do aplicativo foi projetada para ser elegante e moderna, apresentando:
- Design inspirado no *Material 3*.
- Cores vibrantes (Deep Purple) combinadas com cores que indicam status (Verde de Entrada / Vermelho de Saída).
- Animações fluidas na troca de abas e ícones de navegação inferior.

## ⚙️ Como executar o projeto

Certifique-se de que você tem o ambiente Flutter configurado na sua máquina (SDK do Flutter instalado).

1. Clone o repositório ou navegue até o diretório do projeto.
2. Instale as dependências executando:
   ```bash
   flutter pub get
   ```
3. Execute o aplicativo em um emulador ou dispositivo físico:
   ```bash
   flutter run
   ```

## 📄 Estrutura do Projeto

*   **`lib/main.dart`**: Contém toda a lógica principal, temas, rotas, telas e controle de estado do aplicativo em um fluxo contínuo.

---
Desenvolvido com ❤️ usando Flutter.
