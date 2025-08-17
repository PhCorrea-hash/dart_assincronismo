import 'package:dart_assincronismo/exceptions/transaction_exceptions.dart';
import 'package:dart_assincronismo/screens/account_screen.dart';
import 'package:dart_assincronismo/services/transaction_service.dart';

void main() {

  AccountScreen accountScreen = AccountScreen();
  accountScreen.initializeStream();
  accountScreen.runChatBot();

  TransactionService().makeTransaction(idSender: "ID001", idReceiver: "ID002", amount: 5001).catchError((e){
    print(e.message);
    NoFundsException(cause: e.cause, taxes: e.taxes, amount: e.amount).toError();
  }, 
  test: (error) => error is NoFundsException,);
}

// void main() async {
//   AccountScreen accountScreen = AccountScreen();
//   accountScreen.initializeStream();
//   accountScreen.runChatBot();

//   try {
//     await TransactionService().makeTransaction(idSender: "ID001", idReceiver: "ID002", amount: 5001);
//   } on NoFundsException catch (e) {
//     print(e.message);
//     NoFundsException(cause: e.cause, taxes: e.taxes, amount: e.amount).toError();
//   }
// }
