import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/habit_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/habit_tile.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_images.dart';
import 'statistics_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.user != null) {
        Provider.of<HabitProvider>(context, listen: false).listenToHabits(authProvider.user!.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: _selectedIndex == 0 ? const HabitListBody() : const StatisticsScreen(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavItem(0, Icons.grid_view_rounded, 'Habits'),
                _buildNavItem(1, Icons.analytics_rounded, 'Stats'),
              ],
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: _selectedIndex == 0 ? FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addHabit),
        backgroundColor: AppColors.primary,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
      ) : null,
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isSelected ? AppColors.primary : Colors.grey.shade400, size: 28),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(
            color: isSelected ? AppColors.primary : Colors.grey.shade400,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
          )),
        ],
      ),
    );
  }
}

class HabitListBody extends StatelessWidget {
  const HabitListBody({super.key});

  @override
  Widget build(BuildContext context) {
    final habitProvider = context.watch<HabitProvider>();
    final authProvider = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
           if (authProvider.user != null) {
            habitProvider.listenToHabits(authProvider.user!.uid);
          }
        },
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Advanced Photo Header
            SliverAppBar(
              expandedHeight: 180,
              floating: false,
              pinned: true,
              backgroundColor: theme.scaffoldBackgroundColor,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  'Daily Journey',
                  style: TextStyle(
                    fontWeight: FontWeight.w900, 
                    fontSize: 22,
                    color: Colors.white,
                    shadows: [Shadow(color: Colors.black45, blurRadius: 10)],
                  ),
                ),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      AppImages.headerUrl,
                      fit: BoxFit.cover,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.black54, Colors.transparent],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)),
                    child: const CircleAvatar(radius: 14, backgroundColor: Colors.transparent, child: Icon(Icons.person_rounded, color: Colors.white, size: 18)),
                  ),
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.profile),
                ),
              ],
            ),
            
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
            
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverToBoxAdapter(
                child: _buildDynamicProgress(habitProvider),
              ),
            ),
            
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    const Text(
                      'Today\'s Activity',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textSecondary),
                    ),
                    const Spacer(),
                    Icon(Icons.tune_rounded, size: 20, color: Colors.grey.shade400),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            habitProvider.isLoading
                ? const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
                : habitProvider.habits.isEmpty
                    ? SliverFillRemaining(child: _buildEmptyState())
                    : SliverPadding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => HabitTile(habit: habitProvider.habits[index]),
                            childCount: habitProvider.habits.length,
                          ),
                        ),
                      ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicProgress(HabitProvider provider) {
    final progress = provider.todayProgress;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF6366F1), Color(0xFF818CF8)], 
          begin: Alignment.topLeft, 
          end: Alignment.bottomRight
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3), 
            blurRadius: 25, 
            offset: const Offset(0, 12)
          )
        ],
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 75, 
                height: 75, 
                child: CircularProgressIndicator(
                  value: progress, 
                  backgroundColor: Colors.white24, 
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white), 
                  strokeWidth: 10
                )
              ),
              Text(
                '${(progress * 100).toInt()}%', 
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)
              ),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Daily Goal', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(
                  '${provider.todayLogs.length}/${provider.habits.length} habits done', 
                  style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 15)
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.auto_awesome_rounded, size: 100, color: Colors.grey.shade200),
        const SizedBox(height: 16),
        const Text('Ready for Greatness?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
        const Text('Start your first habit to begin!', style: TextStyle(color: Colors.grey)),
      ],
    );
  }
}
