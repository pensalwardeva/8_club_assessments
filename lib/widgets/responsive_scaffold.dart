
import 'package:flutter/material.dart';

import '../constant/constants.dart';
import 'custom_app_bar.dart';


class ResponsiveScaffold extends StatelessWidget {
  final Widget body;
  final String title;

  const ResponsiveScaffold({
    super.key,
    required this.body,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: title),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final targetWidth = 390.0;
            final scale = constraints.maxWidth / targetWidth;
            return SingleChildScrollView(
              padding: EdgeInsets.only(top: 20 * scale),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: targetWidth * scale),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: body,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}