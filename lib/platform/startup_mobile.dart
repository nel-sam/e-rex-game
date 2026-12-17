import 'package:flutter/services.dart';

void configurePlatform() =>
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

/// Only measured on the web.
double? millisecondsSincePageOpened() => null;
