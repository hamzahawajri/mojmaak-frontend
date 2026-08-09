import 'package:flutter/widgets.dart';

/// Root navigator key shared between [GoRouter] and the API client, so the
/// Dio interceptor can redirect to /login on a 401 without needing a
/// BuildContext from the widget that triggered the request.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
