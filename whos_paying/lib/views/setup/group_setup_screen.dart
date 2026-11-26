import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/app_logo.dart';
import '../../viewmodels/group_setup_viewmodel.dart';
import '../../viewmodels/game_viewmodel.dart';
import '../../models/gender.dart';
import '../reveal/reveal_screen.dart';

class GroupSetupScreen extends StatelessWidget {
  const GroupSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.hotPink,
            AppColors.brightPurple,
            AppColors.electricPurple,
          ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Group Setup', style: TextStyle(color: Colors.white)),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                const AppLogo(fontSize: 32),
                const SizedBox(height: AppSpacing.xl),
                Consumer<GroupSetupViewModel>(
                  builder: (context, viewModel, child) {
                    if (viewModel.errorMessage != null) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(viewModel.errorMessage!),
                            backgroundColor: AppColors.brightRed,
                          ),
                        );
                        viewModel.clearError();
                      });
                    }

                    return Column(
                      children: [
                        CustomCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Group Details',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Number of people'),
                                        Slider(
                                          value: viewModel.numberOfPeople.toDouble(),
                                          min: 2,
                                          max: 10,
                                          divisions: 8,
                                          label: viewModel.numberOfPeople.toString(),
                                          onChanged: (value) {
                                            viewModel.setNumberOfPeople(value.toInt());
                                          },
                                        ),
                                        Text(
                                          '${viewModel.numberOfPeople} people',
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('How many people should pay?'),
                                        Slider(
                                          value: viewModel.numberOfPayers.toDouble(),
                                          min: 1,
                                          max: viewModel.numberOfPeople.toDouble(),
                                          divisions: viewModel.numberOfPeople - 1,
                                          label: viewModel.numberOfPayers.toString(),
                                          onChanged: (value) {
                                            viewModel.setNumberOfPayers(value.toInt());
                                          },
                                        ),
                                        Text(
                                          '${viewModel.numberOfPayers} payer(s)',
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        CustomCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Each Person',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: viewModel.people.length,
                                itemBuilder: (context, index) {
                                  final person = viewModel.people[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                                    child: Container(
                                      padding: const EdgeInsets.all(AppSpacing.lg),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(AppBorderRadius.md),
                                        border: Border.all(color: Colors.grey, width: 2),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Person ${index + 1}',
                                            style: const TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                          const SizedBox(height: AppSpacing.md),
                                          TextField(
                                            decoration: const InputDecoration(
                                              border: OutlineInputBorder(),
                                              hintText: 'Name (optional)',
                                              isDense: true,
                                            ),
                                            onChanged: (value) {
                                              viewModel.setPersonName(index, value);
                                            },
                                          ),
                                          const SizedBox(height: AppSpacing.md),
                                          DropdownButtonFormField<Gender>(
                                            value: person.gender,
                                            decoration: const InputDecoration(
                                              border: OutlineInputBorder(),
                                              isDense: true,
                                            ),
                                            items: Gender.values.map((gender) {
                                              return DropdownMenuItem(
                                                value: gender,
                                                child: Text(gender.displayName),
                                              );
                                            }).toList(),
                                            onChanged: (value) {
                                              if (value != null) {
                                                viewModel.setPersonGender(index, value);
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        CustomButton(
                          text: 'Reveal Who Pays!',
                          backgroundColor: AppColors.limeGreen,
                          onPressed: () {
                            if (viewModel.validate()) {
                              final gameViewModel = context.read<GameViewModel>();
                              gameViewModel.startGame(viewModel.people, viewModel.numberOfPayers);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const RevealScreen(),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
