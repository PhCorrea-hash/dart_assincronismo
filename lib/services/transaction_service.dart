import 'dart:convert';
import 'dart:math';
import 'package:dart_assincronismo/api_key.dart';
import 'package:dart_assincronismo/exceptions/transaction_exceptions.dart';

import 'package:dart_assincronismo/helpers/helpers_taxes.dart';
import 'package:dart_assincronismo/models/account.dart';
import 'package:dart_assincronismo/models/transaction.dart';
import 'package:dart_assincronismo/services/account_service.dart';
import 'package:http/http.dart';

class TransactionService {
  AccountService _accountService = AccountService();
  String url = "https://api.github.com/gists/b2ec988d57e221d81d6d1aa55527532f";

  Future<void> makeTransaction({
    required String idSender,
    required String idReceiver,
    required double amount,
  }) async {
    List<Account> listAccount = await _accountService.getAll();

    if (listAccount.where((acc) => acc.id == idSender).isEmpty) {
      throw SenderNotExistsException();
    }
    Account senderAccount = listAccount.firstWhere((acc) => acc.id == idSender);

    if (listAccount.where((acc) => acc.id == idReceiver).isEmpty) {
      throw ReceiverNotExistsException();
    }
    Account receiverAccount = listAccount.firstWhere((acc) => acc.id == idReceiver);

    double taxes = calculateTaxesByAccount(
      sender: senderAccount,
      amount: amount,
    );

    if (senderAccount.balance < amount + taxes) {
      NoFundsException noFundsException = NoFundsException(
        cause: senderAccount,
        amount: amount,
        taxes: taxes,
      );      
      throw noFundsException;
    }

    senderAccount.balance -= (amount + taxes);
    receiverAccount.balance += amount;

    listAccount[listAccount.indexWhere(
      (acc) => acc.id == senderAccount.id,
    )] = senderAccount;

    listAccount[listAccount.indexWhere(
      (acc) => acc.id == receiverAccount.id,
    )] = receiverAccount;

    Transaction transaction = Transaction(
      id: (Random().nextInt(89999) + 10000).toString(),
      senderAccountId: senderAccount.id,
      receiverAccountId: receiverAccount.id,
      dateTime: DateTime.now(),
      amount: amount,
      taxes: taxes,
    );

    await _accountService.save(listAccount);
    await addTransaction(transaction);

    print(senderAccount);
    print(receiverAccount);
    print(calculateTaxesByAccount(sender: senderAccount, amount: amount));
  }

  Future<List<Transaction>> getAll() async {
    Response response = await get(Uri.parse(url));

    Map<String, dynamic> mapResponse = json.decode(response.body);
    List<dynamic> listDynamic =
        json.decode(mapResponse["files"]["transactions.json"]["content"]);

    List<Transaction> listTransactions = [];

    for (dynamic dyn in listDynamic) {
      Map<String, dynamic> mapTrans = dyn as Map<String, dynamic>;
      Transaction transaction = Transaction.fromMap(mapTrans);
      listTransactions.add(transaction);
    }

    return listTransactions;
  }

  addTransaction(Transaction trans) async {
    List<Transaction> listTransactions = await getAll();
    listTransactions.add(trans);
    save(listTransactions);
  }

  save(List<Transaction> listTransactions) async {
    List<Map<String, dynamic>> listMaps = [];

    for (Transaction trans in listTransactions) {
      listMaps.add(trans.toMap());
    }

    String content = json.encode(listMaps);

    await post(
      Uri.parse(url),
      headers: {
        "Authorization": "Bearer $githApiKey",
      },
      body: json.encode({
        "description": "accounts.json",
        "public": true,
        "files": {
          "transactions.json": {"content": content}
        }
      }),
    );
  }
}