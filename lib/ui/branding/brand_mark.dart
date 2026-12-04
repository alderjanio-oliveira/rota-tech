import 'package:app_tracking/core/config/app_identity.dart';
import 'package:flutter/material.dart';

class BrandMark extends StatelessWidget {
  final double size;
  final bool inverse;
  const BrandMark({super.key, this.size = 72, this.inverse = false});
  @override
  Widget build(BuildContext context) => Semantics(
    label: AppIdentity.name,
    image: true,
    child: ExcludeSemantics(
      child: Image.asset(
        inverse || Theme.of(context).brightness == Brightness.dark ? 'assets/branding/symbol.png' : 'assets/branding/symbol-light.png',
        width: size,
        height: size,
        filterQuality: FilterQuality.high,
      ),
    ),
  );
}
