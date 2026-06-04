import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../i18n/translations.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/diagnostic_provider.dart';
import '../../widgets/widgets.dart';
import 'step1_environment.dart';
import 'step2_crops.dart';
import 'step3_objectives.dart';
import 'step4_scenarios.dart';
import 'step5_design.dart';
import 'step6_funding.dart';
import 'step7_action_plan.dart';

class DiagnosticShell extends StatelessWidget {
  const DiagnosticShell({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    final diagP = context.watch<DiagnosticProvider>();
    final step = diagP.step;
    final stepNames = Tr.getList('steps', l);

    final steps = [
      const Step1Environment(),
      const Step2Crops(),
      const Step3Objectives(),
      const Step4Scenarios(),
      const Step5Design(),
      const Step6Funding(),
      const Step7ActionPlan(),
    ];

    bool nextDisabled;
    switch (step) {
      case 2: nextDisabled = diagP.crops.isEmpty; break;
      case 3: nextDisabled = diagP.objectives.isEmpty; break;
      case 4: nextDisabled = diagP.scenarioId == null; break;
      default: nextDisabled = false;
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, size: 22, color: AppColors.green),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          diagP.parcel?.name ?? Tr.get('diagTitle', l),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.green),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: StepProgress(
            current: step,
            total: 7,
            stepName: stepNames.length >= step ? stepNames[step - 1] : '',
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: step - 1,
              children: steps,
            ),
          ),
          if (step < 7)
            BottomNav(
              onBack: step > 1 ? diagP.prevStep : () => Navigator.of(context).pop(),
              onNext: diagP.nextStep,
              backLabel: '◂ ${Tr.get('back', l)}',
              nextLabel: '${Tr.get('next', l)} ▸',
              disabled: nextDisabled,
              loading: diagP.isEnvLoading && step == 1,
              loadingLabel: Tr.get('loading', l),
            ),
        ],
      ),
    );
  }
}
