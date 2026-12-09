import 'package:flutter/material.dart';

/// Spacing and radius tokens for Phum Kasikor.
abstract final class Insets {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  static const EdgeInsets allXs = EdgeInsets.all(xs);
  static const EdgeInsets allSm = EdgeInsets.all(sm);
  static const EdgeInsets allMd = EdgeInsets.all(md);
  static const EdgeInsets allLg = EdgeInsets.all(lg);
  static const EdgeInsets allXl = EdgeInsets.all(xl);
  static const EdgeInsets allXxl = EdgeInsets.all(xxl);

  static const EdgeInsets horizSm = EdgeInsets.symmetric(horizontal: sm);
  static const EdgeInsets horizMd = EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets horizLg = EdgeInsets.symmetric(horizontal: lg);
  static const EdgeInsets horizXl = EdgeInsets.symmetric(horizontal: xl);

  static const EdgeInsets vertSm = EdgeInsets.symmetric(vertical: sm);
  static const EdgeInsets vertMd = EdgeInsets.symmetric(vertical: md);
  static const EdgeInsets vertLg = EdgeInsets.symmetric(vertical: lg);
  static const EdgeInsets vertXl = EdgeInsets.symmetric(vertical: xl);

  static const EdgeInsets onlyTopSm = EdgeInsets.only(top: sm);
  static const EdgeInsets onlyTopMd = EdgeInsets.only(top: md);
  static const EdgeInsets onlyTopLg = EdgeInsets.only(top: lg);
  static const EdgeInsets onlyTopXl = EdgeInsets.only(top: xl);

  static const EdgeInsets onlyBottomSm = EdgeInsets.only(bottom: sm);
  static const EdgeInsets onlyBottomMd = EdgeInsets.only(bottom: md);
  static const EdgeInsets onlyBottomLg = EdgeInsets.only(bottom: lg);
  static const EdgeInsets onlyBottomXl = EdgeInsets.only(bottom: xl);

  static const EdgeInsets symmetricSm = EdgeInsets.symmetric(
    horizontal: sm,
    vertical: sm,
  );
  static const EdgeInsets symmetricMd = EdgeInsets.symmetric(
    horizontal: md,
    vertical: md,
  );
  static const EdgeInsets symmetricLg = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: lg,
  );
  static const EdgeInsets symmetricXl = EdgeInsets.symmetric(
    horizontal: xl,
    vertical: xl,
  );

  // Gap helpers (SizedBox)
  static const SizedBox gapXs = SizedBox(width: xs, height: xs);
  static const SizedBox gapSm = SizedBox(width: sm, height: sm);
  static const SizedBox gapMd = SizedBox(width: md, height: md);
  static const SizedBox gapLg = SizedBox(width: lg, height: lg);
  static const SizedBox gapXl = SizedBox(width: xl, height: xl);
  static const SizedBox gapXxl = SizedBox(width: xxl, height: xxl);

  // Horizontal gaps
  static const SizedBox hGapXs = SizedBox(width: xs);
  static const SizedBox hGapSm = SizedBox(width: sm);
  static const SizedBox hGapMd = SizedBox(width: md);
  static const SizedBox hGapLg = SizedBox(width: lg);
  static const SizedBox hGapXl = SizedBox(width: xl);

  // Vertical gaps
  static const SizedBox vGapXs = SizedBox(height: xs);
  static const SizedBox vGapSm = SizedBox(height: sm);
  static const SizedBox vGapMd = SizedBox(height: md);
  static const SizedBox vGapLg = SizedBox(height: lg);
  static const SizedBox vGapXl = SizedBox(height: xl);

  // Card padding
  static const EdgeInsets card = EdgeInsets.all(md);
}

abstract final class Radii {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double round = 999;

  static const BorderRadius allXs = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius allSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius allMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius allLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius allXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius allXxl = BorderRadius.all(Radius.circular(xxl));
  static const BorderRadius allRound = BorderRadius.all(Radius.circular(round));

  static const BorderRadius topLg = BorderRadius.vertical(
    top: Radius.circular(lg),
  );
  static const BorderRadius topXl = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
  static const BorderRadius bottomLg = BorderRadius.vertical(
    bottom: Radius.circular(lg),
  );
  static const BorderRadius bottomXl = BorderRadius.vertical(
    bottom: Radius.circular(xxl),
  );

  // Convenience getters
  static BorderRadius get rXs => allXs;
  static BorderRadius get rSm => allSm;
  static BorderRadius get rMd => allMd;
  static BorderRadius get rLg => allLg;
  static BorderRadius get rXl => allXl;
  static BorderRadius get rXxl => allXxl;
  static BorderRadius get rPill => allRound;
}
