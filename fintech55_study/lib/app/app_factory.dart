import 'package:fintech55_study/app/fintech_app.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

Widget buildApp({required List<SingleChildWidget> providers}) {
  return MultiProvider(providers: providers, child: const FintechApp());
}
