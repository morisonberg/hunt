import 'package:google_sign_in/google_sign_in.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firebaseAuthProvider = Provider((ref) {
  return FirebaseAuth.instance;
});

final googleSignInProvider = Provider((ref) {
  return GoogleSignIn(scopes: [
    // 例えば、Google Calendarの情報を操作するには、ここに範囲を記載する
    // https://www.googleapis.com/auth/calendar.readonly,
    // https://www.googleapis.com/auth/calendar.events,
  ]);
});

final asyncNotifierProvider = AsyncNotifierProvider<LoginAsyncNotifier, CustomerInfo?>(LoginAsyncNotifier.new);

class LoginAsyncNotifier extends AsyncNotifier<CustomerInfo?> {
  @override
  Future<CustomerInfo?> build() async {
    if(ref.read(googleSignInProvider).currentUser == null){
      return null;
    }else{
      late PurchasesConfiguration configuration;
      configuration = PurchasesConfiguration('goog_rDzrlJtQntgkWMbuvXTIwdpzogM');
      Purchases.configure(configuration);
      return await Purchases.getCustomerInfo();
    }
  }

  Future<void> signIn() async{
    state = await AsyncValue.guard(() async {
      final FirebaseAuth auth = FirebaseAuth.instance;
      //ref.read(googleSignInProvider).signOut();
      final GoogleSignInAccount? googleUser = await ref.read(googleSignInProvider).signIn();
      if (googleUser == null) {
        return null;
      }else {
        // Googleの認証情報を取得
        final GoogleSignInAuthentication googleAuth = await googleUser
            .authentication;
        // Firebase用の資格情報を作成
        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        // Firebaseに認証情報を登録
        final UserCredential userCredential = await auth.signInWithCredential(
            credential);
        final User? user = userCredential.user;
        String uid = '';
        if (user != null) {
          uid = user.uid;
          late PurchasesConfiguration configuration;
          configuration =
              PurchasesConfiguration('goog_rDzrlJtQntgkWMbuvXTIwdpzogM');
          Purchases.configure(configuration);
          await Purchases.logIn(uid);
          return Purchases.getCustomerInfo();
        } else {
          return null;
        }
      }
    });
  }

  Future<void> purchase() async{
    state = await AsyncValue.guard(() async {
      Offerings offerings = await Purchases.getOfferings();
      Package? package;
      package = offerings.all['donation_offering']?.lifetime;
      if(package != null){
        await Purchases.purchasePackage(package);
      }
      return Purchases.getCustomerInfo();
    });
  }
}


