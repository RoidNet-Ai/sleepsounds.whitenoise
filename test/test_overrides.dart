import 'package:sleep_sounds/core/l10n/strings.dart';

/// Tests always run with the English strings contract.
final stringsTestOverride =
    stringsProvider.overrideWithValue(EnStrings());
