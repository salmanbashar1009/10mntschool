/// Deterministic debug switch to simulate one-shot load or save failures.
class DebugFailureSwitch {
  bool _failNextLoad = false;
  bool _failNextSave = false;

  bool get isLoadFailureArmed => _failNextLoad;
  bool get isSaveFailureArmed => _failNextSave;

  void armLoadFailure() => _failNextLoad = true;
  void armSaveFailure() => _failNextSave = true;

  /// Consumes and returns true if a load failure was armed.
  bool consumeLoadFailure() {
    if (!_failNextLoad) return false;
    _failNextLoad = false;
    return true;
  }

  /// Consumes and returns true if a save failure was armed.
  bool consumeSaveFailure() {
    if (!_failNextSave) return false;
    _failNextSave = false;
    return true;
  }
}
