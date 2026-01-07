import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../controller/dashboard_controller.dart';
import '../widgets/progress_chart.dart';


class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DashboardController(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F5F9), // Slate 100 Background
        body: SafeArea(
          child: BlocBuilder<DashboardController, DashboardState>(
            builder: (context, state) {
              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  // --- HEADER ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Your",
                            style: TextStyle(fontSize: 28, height: 1.0, color: Color(0xFF1E293B)),
                          ),
                          Text(
                            "Progress",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              height: 1.0,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                      CircleAvatar(
                        // FIX: withOpacity -> withValues
                        backgroundColor: Colors.teal.withValues(alpha: 0.1),
                        child: const FaIcon(FontAwesomeIcons.user, color: Colors.teal, size: 16),
                      )
                    ],
                  ),

                  const SizedBox(height: 24),

                  // --- STAT CARDS ROW ---
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: "COMPLETION",
                          value: "${state.todayCompletion.toStringAsFixed(0)}%",
                          icon: FontAwesomeIcons.bullseye,
                          color: Colors.indigo,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _StatCard(
                          label: "STREAK",
                          value: "${state.todayStreak} Days",
                          icon: FontAwesomeIcons.fire,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // --- CHART SECTION ---
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          // FIX: withOpacity -> withValues
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Focus History",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF334155),
                              ),
                            ),
                            FaIcon(FontAwesomeIcons.chartSimple, size: 16, color: Colors.grey.shade300),
                          ],
                        ),
                        const SizedBox(height: 24),

                        WeeklyBarChart(values: state.weeklyCompletion),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// --- HELPER WIDGET FOR CARDS ---
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // FIX: withOpacity -> withValues
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  // FIX: withOpacity -> withValues
                  color: color.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: FaIcon(icon, size: 12, color: color),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              // FIX: withOpacity -> withValues
              color: color.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}