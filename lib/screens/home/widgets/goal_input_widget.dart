import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/goal_provider.dart';
import '../../../core/constants/strings.dart';
import '../../../core/constants/colors.dart';

class GoalInputWidget extends StatefulWidget {
  const GoalInputWidget({super.key});

  @override
  State<GoalInputWidget> createState() => _GoalInputWidgetState();
}

class _GoalInputWidgetState extends State<GoalInputWidget> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isExpanded = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _addGoal() async {
    final goalProvider = context.read<GoalProvider>();
    final title = _controller.text.trim();

    if (title.isEmpty) {
      _showSnackBar(AppStrings.emptyGoalMessage);
      return;
    }

    final success = await goalProvider.addGoal(title);
    
    if (success) {
      _controller.clear();
      _focusNode.unfocus();
      setState(() {
        _isExpanded = false;
      });
      
      // 승리 메시지 표시
      if (goalProvider.completedGoalsCount == 0) {
        _showSnackBar('새로운 목표가 추가되었어요! 💪');
      }
    } else if (goalProvider.errorMessage != null) {
      _showSnackBar(goalProvider.errorMessage!);
      goalProvider.clearError();
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GoalProvider>(
      builder: (context, goalProvider, child) {
        return Card(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 헤더
                Row(
                  children: [
                    Icon(
                      Icons.add_task,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppStrings.addGoal,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${goalProvider.todayGoals.length}/3',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // 입력 필드
                TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  decoration: InputDecoration(
                    hintText: AppStrings.goalHint,
                    suffixIcon: IconButton(
                      onPressed: _addGoal,
                      icon: const Icon(Icons.add_circle),
                      color: AppColors.primary,
                    ),
                  ),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _addGoal(),
                  onTap: () {
                    setState(() {
                      _isExpanded = true;
                    });
                  },
                  maxLength: 100,
                  buildCounter: (context, {required currentLength, required isFocused, maxLength}) {
                    if (!_isExpanded) return null;
                    return Text(
                      '$currentLength/$maxLength',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.grey,
                      ),
                    );
                  },
                ),

                // 확장된 상태에서 추가 정보 표시
                if (_isExpanded) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        size: 16,
                        color: AppColors.grey,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '구체적이고 달성 가능한 목표를 설정해보세요',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],

                // 목표 개수 제한 안내
                if (!goalProvider.canAddMoreGoals) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 16,
                          color: AppColors.warning,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            AppStrings.maxGoalsReached,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
