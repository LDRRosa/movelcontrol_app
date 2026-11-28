# MovelControl App (Flutter)

Aplicativo Flutter para o dia a dia de uma marcenaria. Com ele é possível:

- montar **orçamentos**: escolher o cliente e os itens do estoque, ver o total em tempo real e acompanhar o status (em andamento, aprovado, recusado, cancelado);
- cadastrar e editar **itens do estoque**, **fornecedores** e **clientes (pessoa física)**;
- acompanhar um **painel inicial** com indicadores, itens com estoque baixo e orçamentos recentes;
- continuar consultando os dados **sem conexão**, porque o app guarda a última versão das listas.

O app é o front-end da API REST **[MovelControl](https://github.com/LDRRosa/MovelControl)** (Java 17 + Spring Boot).

> **Importante:** o app não tem banco de dados próprio. Todos os cadastros são lidos e gravados na API MovelControl, então **a API precisa estar rodando** antes de abrir o app. Sem ela, o app só mostra os dados que já estavam em cache ou a mensagem *"Não foi possível conectar à API… Verifique se o servidor está rodando."*

---

## Pré-requisitos

| Ferramenta | Versão | Para quê |
|---|---|---|
| [Flutter SDK](https://docs.flutter.dev/get-started/install) | 3.35 ou superior (testado com 3.50) | Rodar o app |
| JDK | 17 ou superior | Rodar a API |
| Git | qualquer | Clonar os projetos |

Conforme a plataforma em que você vai rodar o app:

- **Windows (desktop):** Visual Studio 2022 com a carga de trabalho *"Desenvolvimento para desktop com C++"*.
- **Web:** Google Chrome ou Microsoft Edge.
- **Android:** Android Studio com um emulador configurado, ou um celular com depuração USB ativada.

Rode `flutter doctor` para conferir se está tudo instalado.

---

## Como rodar

### 1. Suba a API MovelControl

A API é um projeto separado. Coloque as duas pastas lado a lado:

```
Documents/
├── MovelControl/        ← API (Spring Boot)
└── movelcontrol_app/    ← este app
```

```bash
git clone https://github.com/LDRRosa/MovelControl.git
cd MovelControl
./mvnw spring-boot:run          # no Windows: .\mvnw.cmd spring-boot:run
```

A API sobe em `http://localhost:8080`. Não é preciso instalar banco de dados nem Maven: ela usa um banco **H2 em memória**, que é recriado a cada inicialização com dados de exemplo (7 itens de estoque, clientes Maria Oliveira e João Santos, fornecedores Madeireira Boa Vista e Ferragens Paraná).

> Como o banco é em memória, **tudo o que for cadastrado some quando a API é reiniciada**.

Para conferir se a API está no ar, abra `http://localhost:8080/item/todos` no navegador. Deve aparecer uma lista em JSON. A documentação interativa fica em `http://localhost:8080/swagger-ui.html`.

### 2. Baixe as dependências do app

Em outro terminal:

```bash
git clone https://github.com/LDRRosa/movelcontrol_app.git
cd movelcontrol_app
flutter pub get
```

### 3. Execute

```bash
flutter run -d windows      # aplicativo de Windows
flutter run -d chrome       # navegador (ou -d edge)
flutter run -d emulator-5554   # emulador Android (veja o id em "flutter devices")
```

---

## Endereço da API em cada plataforma

O app escolhe o endereço da API sozinho (`lib/config/api_config.dart`):

| Onde o app roda | Endereço usado |
|---|---|
| Windows / Web | `http://localhost:8080` |
| Emulador Android | `http://10.0.2.2:8080` (é assim que o emulador enxerga o computador) |
| Celular físico | precisa ser configurado (veja abaixo) |

**Celular físico:** o celular e o computador precisam estar na mesma rede Wi-Fi. Descubra o IP do computador (`ipconfig` no Windows, procure "Endereço IPv4") e use uma das opções:

- no app, abra **Configurações** (ícone de engrenagem no Início), informe `http://SEU_IP:8080`, toque em testar e salve;
- ou passe o endereço na execução: `flutter run --dart-define=API_URL=http://192.168.0.10:8080`.

Se a conexão falhar, libere a porta 8080 no Firewall do Windows para redes privadas.

O endereço salvo em Configurações tem prioridade sobre o automático. Para voltar ao padrão, apague o campo e salve.

---

## Rodando no navegador (CORS)

O navegador só deixa o app falar com a API se a origem estiver liberada no CORS da API. A API libera `http://localhost:5000`.

Por isso o projeto tem o arquivo **`web_dev_config.yaml`**, que fixa o servidor web do Flutter nessa porta:

```yaml
server:
  host: localhost
  port: 5000
```

Assim, `flutter run -d chrome` sempre abre o app em `http://localhost:5000`, sem nenhum parâmetro extra. Esse recurso exige Flutter 3.35 ou superior. Em versões mais antigas, rode `flutter run -d chrome --web-port 5000`.

Para usar outra porta, inclua a origem na API, em `MovelControl/src/main/resources/application.properties`:

```properties
myapp.cors.allowed-origins=${CORS_ALLOWED_ORIGINS:http://localhost:8080,http://localhost:5000}
```

ou defina a variável de ambiente `CORS_ALLOWED_ORIGINS` antes de subir a API.

---

## Funcionalidades

- **Início:** valor total do estoque, orçamentos em aberto e aprovados, itens com estoque baixo e atalhos.
- **Orçamentos:** listagem com filtro por status, busca e soma dos valores. O formulário tem seleção de cliente e itens, controle de quantidade, aviso quando a quantidade passa do estoque e total em tempo real. A tela de detalhe permite trocar o status rapidamente.
- **Cadastros:** abas de Itens, Clientes e Fornecedores, com busca, ordenação, "puxar para atualizar" e "arrastar para excluir" com opção de desfazer.
- **Detalhes:** o cliente mostra o histórico de orçamentos e o fornecedor mostra os pedidos de compra.
- **Formulários:** validação de CPF, CNPJ, e-mail e CEP, máscaras de digitação e preenchimento automático de rua e bairro pelo CEP (ViaCEP, exige internet).
- **Configurações:** tema claro/escuro, endereço da API com teste de conexão, quantidade mínima para "estoque baixo" e limpeza do cache offline.
- **Modo offline:** se a API estiver fora do ar, as listas exibem os últimos dados salvos, com um aviso.
- **Rascunho:** um orçamento novo em edição é salvo automaticamente e restaurado se o app for fechado no meio.

### Dados salvos no aparelho

| O quê | Onde |
|---|---|
| Tema, endereço da API, estoque mínimo, rascunho do orçamento | `shared_preferences` |
| Cache das listas para uso offline | SQLite (`sqflite`). No Windows/Linux, via `sqflite_common_ffi`. **Na web não há SQLite:** o cache fica só em memória e se perde ao fechar a aba. |

---

## Problemas comuns

| Sintoma | Causa provável | Solução |
|---|---|---|
| "Não foi possível conectar à API… Verifique se o servidor está rodando" | API desligada | Suba a API (passo 1) e confira `http://localhost:8080/item/todos` |
| Mesma mensagem, mas a API está rodando e o app está **no navegador** | CORS: o app abriu em uma porta não liberada | Confirme que o app está em `http://localhost:5000` (veja *Rodando no navegador*) |
| Mesma mensagem no **celular físico** | O celular não acha `localhost` | Configure o IP do computador em Configurações e libere a porta 8080 no firewall |
| Mesma mensagem no **emulador Android** | Endereço salvo errado em Configurações | Apague o endereço personalizado para voltar a `http://10.0.2.2:8080` |
| Os cadastros sumiram | A API foi reiniciada (banco H2 em memória) | Comportamento esperado da API |
| Aviso de "dados offline" nas listas | A última carga veio do cache | Verifique a conexão com a API e puxe a lista para atualizar |

---

## Arquitetura

O app segue **MVVM** com **Provider**:

```
models/  →  services/  →  repositories/  →  viewmodels/  →  views/
(dados)     (HTTP)        (API + cache)     (estado)        (telas)
```

```
lib/
├── main.dart              Providers e MaterialApp
├── rotas.dart             Rotas nomeadas (/orcamentos/7, /clientes/3/editar...)
├── config/                Endereço da API
├── models/                Item, Cliente, Fornecedor, Endereco, Orcamento, PedidoFornecedor
├── services/              Cliente HTTP, um service por recurso da API, ViaCEP, cache SQLite
├── repositories/          Preferências, rascunho e repositório "rede primeiro" com cache
├── viewmodels/            Estado das telas (ChangeNotifier)
├── utils/                 Validadores, formatadores e máscaras
└── views/                 Telas: dashboard, orcamento, item, cliente, fornecedor,
                           configuracoes e widgets reutilizáveis
test/                      Testes de validação, parsing da API, ViewModels e persistência
web_dev_config.yaml        Porta fixa (5000) do Flutter Web
```

### Conceitos aplicados

| Conceito | Onde |
|---|---|
| Navegação inferior | `views/home_page.dart`: `NavigationBar` (Início, Orçamentos, Cadastros) + `IndexedStack`. O destino fica no `NavegacaoViewModel` |
| Abas | `views/cadastros_page.dart`: `TabBar` + `TabBarView` com `TabController` controlado pelo ViewModel |
| Rotas nomeadas | `rotas.dart`: mapa central com `onGenerateRoute` e pattern matching |
| Listas | `views/*/..._list_view.dart`: `ListView.builder`, busca, filtros, puxar para atualizar |
| Estado (Provider) | `main.dart`: `MultiProvider`/`ChangeNotifierProvider`. As telas usam `Consumer`, `context.watch`, `context.select` e `context.read` |
| Estado derivado | `DashboardViewModel` via `ProxyProvider3`, recalculado sempre que itens, clientes ou orçamentos mudam |
| ViewModel combinando dados | `OrcamentoFormViewModel` (clientes + itens) e `ClienteDetalhePage` (cliente + histórico de orçamentos) |
| Provider com escopo de tela | `rotas.dart`: o formulário de orçamento e o detalhe do fornecedor recebem seu próprio `ChangeNotifierProvider` |
| Validação | `Form` + `GlobalKey<FormState>` + `TextFormField.validator` (`utils/validadores.dart`) |
| Consumo de API | `services/api_client.dart` (pacote `http`: GET/POST/PUT/DELETE) e `services/cep_service.dart` (ViaCEP) |
| Preferências | `repositories/configuracoes_repository.dart` + `ConfiguracoesViewModel` (`shared_preferences`) |
| Banco local | `services/cache_local_service.dart` (singleton) + `repositories/repositorio_com_cache.dart` (`sqflite`) |
| Máscaras de digitação | `utils/mascaras.dart`: `TextInputFormatter` para CPF, CNPJ, CEP, telefone e moeda |
| Gestos | `Dismissible` nas listas: arrastar para excluir, com "Desfazer" |

---

## Testes

```bash
flutter test
```

Os testes não precisam da API rodando: as respostas HTTP são simuladas.

---

## Particularidades da API tratadas pelo app

- **Itens:** o `PUT /item/atualizar/{id}` usa o `id` do corpo da requisição, então o app sempre envia o `id` (sem ele, a API criaria um registro novo).
- **Clientes:** a resposta de `/pf/listar` não tem o campo `id`, então o app extrai o id dos links HATEOAS. Quando não há clientes, a API responde 404, e o app trata isso como lista vazia.
- **Fornecedores:** `/fornecedor/buscartudo` devolve uma coleção HAL (`_embedded`). A coluna `cnpj` tem 14 caracteres, então o CNPJ é enviado só com dígitos.
- **Datas:** a API devolve datas com e sem horário/fuso. O app usa só a parte da data, para o dia não mudar por causa do fuso.
