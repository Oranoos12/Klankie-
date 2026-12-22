import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:klankie/core/router/app_router.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/features/words/data/words_repository.dart';
import 'package:klankie/features/words/domain/words_data.dart';
import 'package:klankie/features/words/presentation/widgets/kern_list.dart';
import 'package:klankie/shared/widgets/widgets.dart';

// "Woorden schrijven": eerst een kern kiezen, zoals op school.
class WordsScreen extends ConsumerWidget {
  const WordsScreen({super.key});

  void openKern(BuildContext context, int kernIndex) {
    context.push(AppRoutes.wordsKern(kernIndex));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // AsyncValue: laden, fout of klaar. when() kiest wat we tonen.
    AsyncValue<WordsData> words = ref.watch(wordsProvider);
    Widget content = words.when(
      loading: () {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.orange),
        );
      },
      error: (error, stackTrace) {
        return Center(child: Text(Texts.loadError, style: AppText.normal(18)));
      },
      data: (data) {
        return KernList(
          kernen: data.kernen,
          onTap: (index) {
            openKern(context, index);
          },
        );
      },
    );

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ScreenHeader(title: Texts.woorden),
              const SizedBox(height: 16),
              Text(Texts.chooseKern, style: AppText.normal(18)),
              const SizedBox(height: 8),
              Expanded(child: content),
            ],
          ),
        ),
      ),
    );
  }
}
