import 'dart:convert';
import 'dart:io';

import 'package:coniugatto/data/enums/italian_auxiliary.dart';
import 'package:coniugatto/data/enums/italian_tense.dart';
import 'package:coniugatto/data/enums/pronoun.dart';
import 'package:coniugatto/data/models/verb_dto.dart';
import 'package:coniugatto/domain/models/enums/auxiliary_filter.dart';
import 'package:coniugatto/domain/models/enums/verb_ending_filter.dart';
import 'package:coniugatto/domain/models/enums/verb_favourite_filter.dart';
import 'package:coniugatto/domain/models/enums/verb_irregularity_filter.dart';
import 'package:coniugatto/domain/models/question.dart';
import 'package:coniugatto/domain/models/tenses/conjugation.dart';
import 'package:coniugatto/domain/models/tenses/tense.dart';
import 'package:coniugatto/domain/models/verb.dart';
import 'package:coniugatto/domain/service/history_service.dart';
import 'package:coniugatto/domain/service/shared_preference_service.dart';
import 'package:coniugatto/presentation/review/view_models/review_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSharedPreferenceService extends Mock implements SharedPreferenceService {}

class MockHistoryService extends Mock implements HistoryService {}
class MockVerb extends Mock implements Verb {}
class MockTense extends Mock implements Tense {}
class MockConjugation extends Mock implements Conjugation {}
class FakeQuestion extends Fake implements Question {}

void main() {
  late MockSharedPreferenceService mockPreferences;
  late MockHistoryService mockHistory;
  late ReviewViewModel viewModel;

  setUpAll(() {
    registerFallbackValue(VerbFavouriteFilter.all);
    registerFallbackValue(AuxiliaryFilter.any);
    registerFallbackValue(VerbEndingFilter.all);
    registerFallbackValue(VerbIrregularityFilter.any);
    registerFallbackValue(ItalianTense.presentIndicative);
    registerFallbackValue(Pronoun.firstSingular);
    registerFallbackValue(MockTense());
    registerFallbackValue(FakeQuestion());
  });

  setUp(() {
    mockPreferences = MockSharedPreferenceService();
    mockHistory = MockHistoryService();

    when(() => mockPreferences.initializationFuture)
        .thenAnswer((_) async => {});
    when(() => mockPreferences.loadVerbFavouriteFilter())
        .thenReturn(VerbFavouriteFilter.all);
    when(() => mockPreferences.loadAuxiliaryFilter())
        .thenReturn(AuxiliaryFilter.any);
    when(() => mockPreferences.loadVerbEndingFilter())
        .thenReturn(VerbEndingFilter.all);
    when(() => mockPreferences.loadVerbIrregularityFilter())
        .thenReturn(VerbIrregularityFilter.any);
    when(() => mockPreferences.loadTenses())
        .thenReturn(ItalianTense.values);
    when(() => mockPreferences.loadPronouns())
        .thenReturn(Pronoun.values);

    viewModel = ReviewViewModel(mockPreferences, mockHistory);
  });

  test('should update verbs and find quizzable verbs with ALL filters active', () {
    final verb = MockVerb();
    final tense = MockTense();
    final conjugation = MockConjugation();
    when(() => verb.auxiliaries).thenReturn([ItalianAuxiliary.avere]);
    when(() => verb.getTense(any())).thenReturn((_) => tense);
    when(() => verb.italianInfinitive).thenReturn("parlare");
    when(() => tense.type).thenReturn(ItalianTense.presentIndicative);
    when(() => tense[any()]).thenReturn(conjugation);
    when(() => conjugation.italian).thenReturn("parlo");

    viewModel.updateVerbs([verb]);

    expect(viewModel.hasQuizzableQuestions, isTrue);
    expect(viewModel.currentSolution, "parlo");
  });

  test('should return no quizzable verbs when auxiliary filter excludes verb', () {
    final verb = MockVerb();
    when(() => verb.auxiliaries).thenReturn([ItalianAuxiliary.essere]);
    when(() => verb.italianInfinitive).thenReturn("andare");
    when(() => verb.id).thenReturn("andare");

    when(() => mockPreferences.loadAuxiliaryFilter())
        .thenReturn(AuxiliaryFilter.avere);

    when(() => mockPreferences.loadVerbFavouriteFilter())
        .thenReturn(VerbFavouriteFilter.top25);

    viewModel.updateVerbs([verb]);

    expect(viewModel.hasQuizzableQuestions, isFalse);
  });

  test('should return no quizzable verbs when ending filter excludes verb', () {
    final verb = MockVerb();
    when(() => verb.auxiliaries).thenReturn([ItalianAuxiliary.avere]);
    when(() => verb.italianInfinitive).thenReturn("dormire");
    when(() => verb.ending).thenReturn("IRE");

    when(() => mockPreferences.loadVerbEndingFilter())
        .thenReturn(VerbEndingFilter.inAre);

    viewModel.updateVerbs([verb]);

    expect(viewModel.hasQuizzableQuestions, isFalse);
  });

  test('should return no quizzable verbs when irregularity filter excludes verb', () {
    final verb = MockVerb();
    when(() => verb.auxiliaries).thenReturn([ItalianAuxiliary.avere]);
    when(() => verb.isRegular).thenReturn(false);
    when(() => verb.italianInfinitive).thenReturn("venire");

    when(() => mockPreferences.loadVerbIrregularityFilter())
        .thenReturn(VerbIrregularityFilter.regular);

    viewModel.updateVerbs([verb]);

    expect(viewModel.hasQuizzableQuestions, isFalse);
  });

  test('should return no quizzable verbs when favourite filter excludes verb', () {
    final verb = MockVerb();
    when(() => verb.auxiliaries).thenReturn([ItalianAuxiliary.avere]);
    when(() => verb.isRegular).thenReturn(false);
    when(() => verb.italianInfinitive).thenReturn("dormire");
    when(() => verb.id).thenReturn("dormire");

    when(() => mockPreferences.loadVerbFavouriteFilter())
        .thenReturn(VerbFavouriteFilter.top25);

    viewModel.updateVerbs([verb]);

    expect(viewModel.hasQuizzableQuestions, isFalse);
  });

  group('with bundled verbs', () {
    late List<Verb> verbs;

    setUpAll(() {
      final data = json.decode(File('assets/data/verbs.json').readAsStringSync()) as List<dynamic>;
      verbs = data.map((json) => Verb.fromDTO(VerbDTO.fromJson(json))).toList();
    });

    test('should return no quizzable questions when only imperative and "io" are selected', () {
      when(() => mockPreferences.loadTenses())
          .thenReturn([ItalianTense.positiveImperative, ItalianTense.negativeImperative]);
      when(() => mockPreferences.loadPronouns()).thenReturn([Pronoun.firstSingular]);

      viewModel.updateVerbs(verbs);

      expect(viewModel.hasQuizzableQuestions, isFalse);
      expect(viewModel.hasCurrentQuestion, isFalse);
    });

    test('should return no quizzable questions when verb has no imperative', () {
      when(() => mockPreferences.loadTenses()).thenReturn([ItalianTense.positiveImperative]);

      viewModel.updateVerbs(verbs.where((verb) => verb.id == 'potere').toList());

      expect(viewModel.hasQuizzableQuestions, isFalse);
    });

    test('should recover when filters are changed to a valid combination', () {
      when(() => mockPreferences.loadTenses()).thenReturn([ItalianTense.positiveImperative]);
      when(() => mockPreferences.loadPronouns()).thenReturn([Pronoun.firstSingular]);
      viewModel.updateVerbs(verbs);
      expect(viewModel.hasQuizzableQuestions, isFalse);

      when(() => mockPreferences.loadPronouns()).thenReturn([Pronoun.secondSingular]);
      viewModel.updateQuiz();

      expect(viewModel.hasQuizzableQuestions, isTrue);
      expect(viewModel.currentSolution, isNotNull);
    });

    test('should always find a question when only few combinations are valid', () {
      when(() => mockHistory.addQuestion(any())).thenAnswer((_) async {});
      when(() => mockPreferences.loadTenses())
          .thenReturn([ItalianTense.positiveImperative, ItalianTense.presentIndicative]);
      when(() => mockPreferences.loadPronouns()).thenReturn([Pronoun.firstSingular]);

      viewModel.updateVerbs(verbs);

      for (var i = 0; i < 50; i++) {
        expect(viewModel.currentSolution, isNotNull);
        viewModel.createNewQuestion();
      }
    });
  });
}
