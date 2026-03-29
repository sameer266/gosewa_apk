import 'package:flutter/material.dart';

/// Global navigator key — used for navigation from outside the widget tree
/// (e.g. API error handlers, Dio interceptors, services).
/// Passed to MaterialApp via `navigatorKey: navigatorKey`.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
