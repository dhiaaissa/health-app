import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/core/widgets/enhanced_widgets.dart';
import 'package:SurgeryPrepa/features/auth/presentation/providers/auth_provider.dart';
import 'package:SurgeryPrepa/features/dashboard/presentation/widgets/calendar_selector.dart';
import 'package:SurgeryPrepa/features/dashboard/presentation/widgets/schedule_item.dart';
import 'package:SurgeryPrepa/features/dashboard/presentation/widgets/top_header.dart';
import 'package:SurgeryPrepa/features/dashboard/presentation/widgets/fasting_status_card.dart';
import 'package:SurgeryPrepa/features/medication/presentation/providers/medication_provider.dart';
import 'package:SurgeryPrepa/features/fasting/presentation/providers/fasting_provider.dart';
import 'package:SurgeryPrepa/features/chat/presentation/views/conversations_list_screen.dart';
import 'package:SurgeryPrepa/features/chatbot/presentation/views/chatbot_screen.dart';
import 'package:SurgeryPrepa/features/profile/presentation/views/manage_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _selectedDate = DateTime.now();
  int _selectedIndex = 0;
  bool _medicationsFetched = false;
  bool _fastingFetched = false;

  List medFilter(List meds, DateTime date) {
    final List result = [];

    final d = DateTime(date.year, date.month, date.day);

    for (final m in meds) {
      try {
        final start = m.startDate != null
            ? DateTime.parse(m.startDate)
            : null;

        final end = m.endDate != null
            ? DateTime.parse(m.endDate)
            : null;

        final startDay = start == null
            ? null
            : DateTime(start.year, start.month, start.day);

        final endDay = end == null
            ? null
            : DateTime(end.year, end.month, end.day);

        final bool afterStart =
            startDay == null || !d.isBefore(startDay);
        final bool beforeEnd =
            endDay == null || !d.isAfter(endDay);

        if (afterStart && beforeEnd) {
          result.add(m);
        }
      } catch (_) {
        result.add(m);
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final displayName =
        (user is Map && user['name'] != null) ? user['name'] : 'Invité';

    final medProv = context.watch<MedicationProvider>();
    final fastingProv = context.watch<FastingProvider>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_medicationsFetched && !medProv.loading && medProv.medications.isEmpty) {
        _medicationsFetched = true;
        medProv.fetchMedications();
      }
      if (!_fastingFetched && !fastingProv.isLoading && fastingProv.instructions.isEmpty) {
        _fastingFetched = true;
        fastingProv.fetchFastingInstructions();
      }
    });

    final medsForDate =
        medFilter(medProv.medications, _selectedDate);
    
    final upcomingOp = fastingProv.nextUpcomingInstruction;

    // Build the home content as a widget so we can reuse it in the pages list
    final Widget homeContent = SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TopHeader(),

          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (upcomingOp != null) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                      child: Text(
                        'Prochaine intervention',
                        style: AppTextStyles.sectionHeader,
                      ),
                    ),
                    FastingStatusCard(instruction: upcomingOp),
                  ],

                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Votre calendrier de médicaments',
                          style: AppTextStyles.screenTitle.copyWith(fontSize: 22),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Gérez et suivez vos médicaments quotidiens',
                          style: AppTextStyles.screenSubtitle,
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: CalendarSelector(
                      onDateChanged: (dt) {
                        setState(() {
                          _selectedDate = DateTime(dt.year, dt.month, dt.day);
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (medProv.loading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryMedium),
                                strokeWidth: 3,
                              ),
                            ),
                          ),

                        if (!medProv.loading && medsForDate.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 60),
                            child: Center(
                              child: GlassContainer(
                                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const TintedIcon(
                                      icon: Icons.check_circle_outline,
                                      color: AppColors.primaryMedium,
                                      size: 72,
                                      iconSize: 40,
                                    ),
                                    const SizedBox(height: 20),
                                    Text(
                                      "Aucun médicament prévu",
                                      style: AppTextStyles.cardTitle.copyWith(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "Tout est prêt pour cette journée !",
                                      style: AppTextStyles.cardSubtitle,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                        if (!medProv.loading && medsForDate.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.only(left: 4, bottom: 8),
                            child: Text(
                              '${medsForDate.length} médicament${medsForDate.length > 1 ? 's' : ''} aujourd\'hui',
                              style: AppTextStyles.bodySmall.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          for (final med in medsForDate)
                            for (final time in med.times)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: ScheduleItem(
                                  time: time,
                                  title: med.name,
                                  subtitle: med.dosage ?? (med.notes ?? 'Aucune information supplémentaire'),
                                  icon: Icons.medication,
                                  iconBg: AppColors.surfaceVariant,
                                  subtitleColor: AppColors.textTertiary,
                                ),
                              ),
                        ],

                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    final List<Widget> pages = [
      homeContent,
      const ChatbotScreen(),
      const ConversationsListScreen(),
      const ManageScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primaryMedium,
        unselectedItemColor: AppColors.textHint,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_filled),
            label: "Accueil",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.support_agent_outlined),
            label: "Assistance",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: "Messages",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: "Profil",
          ),
        ],
      ),
    );
  }
}
