import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'repositories/auth_repository.dart';
import 'repositories/characteristic_repository.dart';
import 'repositories/trait_bank_repository.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/group_setup_viewmodel.dart';
import 'viewmodels/game_viewmodel.dart';
import 'viewmodels/ai_game_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authRepository = AuthRepository();
  final characteristicRepository = CharacteristicRepository();
  final traitBankRepository = TraitBankRepository();

  final authViewModel = AuthViewModel(authRepository: authRepository);
  await authViewModel.checkSession();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authViewModel),
        ChangeNotifierProvider(
          create: (_) => GroupSetupViewModel(),
        ),
        ChangeNotifierProvider(
          create: (_) => GameViewModel(
            characteristicRepository: characteristicRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AiGameViewModel(repository: traitBankRepository)..init(),
        ),
      ],
      child: const App(),
    ),
  );
}