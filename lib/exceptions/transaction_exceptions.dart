import 'package:dart_assincronismo/models/account.dart';

class SenderNotExistsException implements Exception {} 

class ReceiverNotExistsException implements Exception {}

class NoFundsException implements Exception {
  String message;
  Account cause;
  double amount;
  double taxes;

  NoFundsException({
    this.message = "Fundos insuficientes para a transação",
    required this.cause,
    required this.amount,
    required this.taxes,
  });

  void toError() {
    print("Transação não realizada \n Cause: ${this.cause} \n Saldo em conta: ${this.cause.balance} \n Taxas: ${this.taxes} \n Valor a ser transferido: ${this.amount}");
  }
}