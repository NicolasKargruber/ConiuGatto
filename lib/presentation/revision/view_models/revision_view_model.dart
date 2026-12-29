import 'package:flutter/foundation.dart';

import '../../../domain/models/question.dart';
import '../../view_model.dart';

class RevisionViewModel extends ViewModel {
  static final _logTag = (RevisionViewModel).toString();

  final List<Question> _questions;
  List<Question> get questions => _questions;

  RevisionViewModel(this._questions);

  // Initialized in Parent Constructor
  @override
  Future initialize() async {
    debugPrint("$_logTag | initialize()");
  }
}
