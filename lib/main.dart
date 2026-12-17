import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/theme.dart';
import 'features/visits/presentation/screens/dashboard.dart';

void main() => runApp(
  ProviderScope(
    child: MaterialApp(
      title: 'FieldLog',
      debugShowCheckedModeBanner: false,
      theme: fieldTheme,
      home: const Dashboard(),
    ),
  ),
);
