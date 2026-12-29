
import '../../view_model.dart';

class QuizLengthViewModel extends ViewModel {
  static final _logTag = (QuizLengthViewModel).toString();

  @override
  Future initialize() async {}

  int _quizLength = 5;
  int get quizLength => _quizLength;
  Function()? get increment => _quizLength < 50 ? _increment : null;
  Function()? get decrement => _quizLength > 5 ? _decrement : null;

  void _increment() {
    _quizLength+=5;
    notifyListeners();
  }

  void _decrement() {
    _quizLength-=5;
    notifyListeners();
  }
}
