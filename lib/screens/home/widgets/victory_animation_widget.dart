import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/goal_provider.dart';
import '../../../core/constants/colors.dart';

class VictoryAnimationWidget extends StatelessWidget {
  const VictoryAnimationWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GoalProvider>(
      builder: (context, goalProvider, child) {
        // 완전 승리가 아니면 아무것도 표시하지 않음
        if (!goalProvider.isAllCompleted || goalProvider.todayGoals.isEmpty) {
          return const SizedBox();
        }
        
        // 간단한 승리 표시
        return const SizedBox();
      },
    );
  }
}
