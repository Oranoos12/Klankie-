import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:klankie/core/router/app_router.dart';
import 'package:klankie/features/welcome/domain/name_validator.dart';
import 'package:klankie/features/progress/presentation/progress_notifier.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/shared/widgets/widgets.dart';

// Eerste scherm: het kind typt zijn naam (alleen de voornaam, op het toestel).
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() {
    return _WelcomeScreenState();
  }
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final TextEditingController nameController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  Future<void> start() async {
    String name = NameValidator.clean(nameController.text);
    if (NameValidator.isValid(name) == false) {
      return;
    }
    await ref.read(progressProvider.notifier).saveName(name);
    if (!mounted) {
      return;
    }
    // go(): het startscherm vervangt het welkomstscherm (geen terugpijl).
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    const Widget title = _TitlePart();
    Widget form = _NameForm(controller: nameController, onStart: start);

    // Staand: titel boven het formulier. Liggend: naast elkaar.
    Widget content = Column(children: [title, const SizedBox(height: 8), form]);
    if (isLandscape(context)) {
      content = Row(
        children: [
          const Expanded(child: title),
          const SizedBox(width: 32),
          Expanded(child: form),
        ],
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: content,
          ),
        ),
      ),
    );
  }
}

// Het hamstertje en "Hallo!".
class _TitlePart extends StatelessWidget {
  const _TitlePart();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Mascot(size: 140),
        const SizedBox(height: 24),
        Text(Texts.welcomeHello, style: AppText.title(40)),
      ],
    );
  }
}

// De vraag, het tekstvak voor de naam en de startknop.
class _NameForm extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onStart;

  const _NameForm({required this.controller, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(Texts.welcomeQuestion, style: AppText.normal(22)),
        const SizedBox(height: 24),
        ChunkyBox(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            controller: controller,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.words,
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            inputFormatters: NameValidator.inputFormatters(),
            onSubmitted: (value) => onStart(),
            style: AppText.title(26),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: Texts.welcomeHint,
            ),
          ),
        ),
        const SizedBox(height: 24),
        BigButton(
          label: Texts.welcomeStart,
          color: AppColors.orange,
          onTap: onStart,
        ),
      ],
    );
  }
}
