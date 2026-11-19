import 'package:bloc/bloc.dart';

/// For the app-wide cubits that forget their data on log out: an answer to
/// a call sent before [newSession] (e.g. a load still on its way when the
/// session expired) must not bring the previous account's data back.
mixin SessionScope<S> on Cubit<S> {
  int _session = 0;

  /// The session a call starts in: check it with [isCurrent] when the
  /// answer arrives.
  int get session => _session;

  /// Neither closed nor reset since [session].
  bool isCurrent(int session) => !isClosed && session == _session;

  /// Ends the session: the answers to the calls already sent are dropped.
  void newSession() => _session++;
}
