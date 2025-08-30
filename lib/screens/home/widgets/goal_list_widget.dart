import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/goal_provider.dart';
import '../../../models/victory_goal.dart';
import '../../../core/constants/strings.dart';
import '../../../core/constants/colors.dart';

class GoalListWidget extends StatelessWidget {
  const GoalListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GoalProvider>(
      builder: (context, goalProvider, child) {
        if (goalProvider.todayGoals.isEmpty) {
          return _buildEmptyState(context);
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 80),
          itemCount: goalProvider.todayGoals.length,
          itemBuilder: (context, index) {
            final goal = goalProvider.todayGoals[index];
            return _GoalItem(
              goal: goal,
              index: index,
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 64,
            color: AppColors.grey.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            '아직 목표가 없어요',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '오늘의 첫 번째 승리 목표를\n추가해보세요!',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _GoalItem extends StatelessWidget {
  final VictoryGoal goal;
  final int index;

  const _GoalItem({
    required this.goal,
    required this.index,
  });

  void _toggleGoal(BuildContext context) async {
    final goalProvider = context.read<GoalProvider>();
    final success = await goalProvider.toggleGoalCompletion(goal.id);
    
    if (success) {
      // 완료 시 승리 메시지 표시
      if (!goal.isCompleted) {
        final message = goalProvider.victoryMessage;
        if (message.isNotEmpty) {
          _showVictoryMessage(context, message);
        }
      }
    }
  }

  void _showVictoryMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.celebration,
              color: AppColors.white,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    final goalProvider = context.read<GoalProvider>();
    
    // 과거 날짜는 수정 불가
    if (goalProvider.isSelectedDateInPast) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('과거의 목표는 수정할 수 없어요'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final controller = TextEditingController(text: goal.title);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('목표 수정'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: '목표',
            hintText: AppStrings.goalHint,
          ),
          maxLength: 100,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              final newTitle = controller.text.trim();
              if (newTitle.isNotEmpty) {
                final success = await goalProvider.updateGoal(goal.id, newTitle);
                if (success && context.mounted) {
                  Navigator.of(context).pop();
                }
              }
            },
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );
    
    controller.dispose();
  }

  void _showDeleteDialog(BuildContext context) {
    final goalProvider = context.read<GoalProvider>();
    
    // 과거 날짜는 삭제 불가
    if (goalProvider.isSelectedDateInPast) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('과거의 목표는 삭제할 수 없어요'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('목표 삭제'),
        content: Text('정말 "${goal.title}" 목표를 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () async {
              final success = await goalProvider.deleteGoal(goal.id);
              if (success && context.mounted) {
                Navigator.of(context).pop();
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final goalProvider = context.watch<GoalProvider>();
    final canEdit = goalProvider.isSelectedDateToday;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: InkWell(
          onTap: canEdit ? () => _toggleGoal(context) : null,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // 순서 번호
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: goal.isCompleted 
                      ? AppColors.success 
                      : AppColors.lightGrey,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: goal.isCompleted
                      ? const Icon(
                          Icons.check,
                          color: AppColors.white,
                          size: 18,
                        )
                      : Text(
                          '${index + 1}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGrey,
                          ),
                        ),
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // 목표 텍스트
                Expanded(
                  child: Text(
                    goal.title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      decoration: goal.isCompleted 
                        ? TextDecoration.lineThrough 
                        : null,
                      color: goal.isCompleted 
                        ? AppColors.grey 
                        : AppColors.darkGrey,
                    ),
                  ),
                ),
                
                // 체크박스
                Checkbox(
                  value: goal.isCompleted,
                  onChanged: canEdit ? (_) => _toggleGoal(context) : null,
                ),
                
                // 메뉴 버튼 (오늘 날짜만)
                if (canEdit)
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'edit':
                          _showEditDialog(context);
                          break;
                        case 'delete':
                          _showDeleteDialog(context);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit),
                            SizedBox(width: 8),
                            Text(AppStrings.edit),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: AppColors.error),
                            SizedBox(width: 8),
                            Text(AppStrings.delete, style: TextStyle(color: AppColors.error)),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
