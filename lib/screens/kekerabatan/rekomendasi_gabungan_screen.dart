import 'package:flutter/material.dart';
import '../../models/domba_model.dart';
import 'rekomendasi_ranking_screen.dart';

class RekomendasiGabunganScreen extends StatelessWidget {
  final DombaModel? initialDomba;

  const RekomendasiGabunganScreen({super.key, this.initialDomba});

  @override
  Widget build(BuildContext context) {
    return RekomendasiRankingScreen(
      initialDomba: initialDomba,
      initialMode: 'gabungan',
    );
  }
}
