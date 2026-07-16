import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'splash_provider.g.dart';

@riverpod
class SplashComplete extends _$SplashComplete {
  @override
  bool build() => false;

  void complete() {
    state = true;
  }
}
