import 'dart:async';

import 'package:dart_assincronismo/api_key.dart';
import 'package:dart_assincronismo/models/account.dart';
import 'package:http/http.dart';
import 'dart:convert';

class AccountService {
  StreamController<String> _streamController = StreamController<String>();
  Stream<String> get streamInfos => _streamController.stream;
  String url = "https://api.github.com/gists/b2ec988d57e221d81d6d1aa55527532f";

  Future<List<Account>> getAll() async {
    try {
      Response response = await get(Uri.parse(url));
      _streamController.add("${DateTime.now()} | Requisição de leitura");
      
      Map<String, dynamic> mapResponse = json.decode(response.body);
      List<dynamic> listDynamic = json.decode(mapResponse["files"]["accounts.json"]["content"]);
      
      List<Account> listAccounts = [];
      
      for (dynamic dyn in listDynamic) {
        Map<String, dynamic> mapAcoount = dyn as Map<String, dynamic>;
        Account account = Account.fromMap(mapAcoount);
        listAccounts.add(account);
      }
      
      return listAccounts;
    } on Exception catch (e) {
      print(e);
      return [];
    }
  }

  addAccount(Account account) async {
    List<Account> listaContas = await getAll();
    listaContas.add(account);
    save(listaContas, accountName: account.name);
  }

  save(List<Account> listAccounts, {String accountName = ""}) async {
    List<Map<String, dynamic>> listContent = [];
    for (Account account in listAccounts) {
      listContent.add(account.toMap());
    }

    String content = json.encode(listContent);

    Response response = await post(
      Uri.parse(url), 
      headers: {
        "Authorization" : "Bearer $githApiKey"
      },
      body: json.encode({
        "description": "accounts.json",
        "public": true,
        "files": {
          "accounts.json": {
            "content": content,
          }
        }
      }),
    );

    if (response.statusCode.toString()[0] == "2") {
      _streamController.add("${DateTime.now()} | Requisição de adição bem sucedida");
    } else {
      _streamController.add("${DateTime.now()} | Requisição de adição falhou");
    }
  }
}