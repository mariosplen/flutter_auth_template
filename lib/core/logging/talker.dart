import 'package:flutter/foundation.dart';
import 'package:talker/talker.dart';
import 'package:talker_bloc_logger/talker_bloc_logger.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';

/// The app's logger, on only in debug builds. Never log passwords or tokens.
final talker = Talker(
  // The analyzer assumes debug mode, but this is false in a release build.
  // ignore: avoid_redundant_argument_values
  settings: TalkerSettings(enabled: kDebugMode),
);

/// Logs every request, without the data, because it has passwords and tokens.
final httpLogger = TalkerDioLogger(
  talker: talker,
  settings: const TalkerDioLoggerSettings(
    printRequestData: false,
    printRequestHeaders: true,
    printRequestExtra: true,
    printResponseData: false,
    hiddenHeaders: {'apikey', 'authorization'},
  ),
);

/// Logs every change of every cubit.
final cubitLogger = TalkerBlocObserver(
  talker: talker,
  // off by default, but cubits are not logged without it
  settings: const TalkerBlocLoggerSettings(
    printChanges: true,
    printCreations: true,
    printClosings: true,
  ),
);
