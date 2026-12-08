import 'package:flutter/material.dart';

import '../models/medicine.dart';
import '../theme.dart';
import '../widgets/app_scope.dart';
import '../widgets/art.dart';
import '../widgets/medicine_card.dart';
import 'add_medicine_screen.dart';

enum _Filter { all, upcoming, taken, missed }

const _filterLabels = {
  _Filter.all: 'All',
  _Filter.upcoming: 'Upcoming',
  _Filter.taken: 'Taken',
  _Filter.missed: 'Missed',
};

const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December'
];

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  _Filter _filter = _Filter.all;

  bool _matches(DoseStatus s) {
    switch (_filter) {
      case _Filter.all:
        return true;
      case _Filter.upcoming:
        return s == DoseStatus.upcoming || s == DoseStatus.dueNow;
      case _Filter.taken:
        return s == DoseStatus.taken;
      case _Filter.missed:
        return s == DoseStatus.missed;
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _confirmDelete(Medicine m) async {
    final app = AppScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${m.name}?'),
        content: const Text('This medicine and its reminder will be removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Palette.coral),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await app.deleteMedicine(m.id);
      if (mounted) _snack('${m.name} deleted.');
    }
  }

  Future<void> _confirmLogout() async {
    final app = AppScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You can log in again any time.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Stay')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Log out')),
        ],
      ),
    );
    if (ok == true) await app.logout();
  }

  Future<void> _take(Medicine m) async {
    await AppScope.of(context).markTaken(m.id);
    if (mounted) _snack('${m.name} marked as taken. Well done!');
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final now = app.now;
    final all = app.medicines;
    final visible = all.where((m) => _matches(m.statusAt(now))).toList();
    final due = all.where((m) => m.statusAt(now) == DoseStatus.dueNow).toList();
    final total = app.totalCount;
    final taken = app.takenCount;
    final progress = total == 0 ? 0.0 : taken / total;
    final next = app.nextUp;

    String heroMessage;
    if (total == 0) {
      heroMessage = 'Add your first medicine to begin.';
    } else if (taken == total) {
      heroMessage = 'All done for today. Well done!';
    } else if (due.isNotEmpty) {
      heroMessage = '${due.length} medicine${due.length > 1 ? 's' : ''} due now.';
    } else if (next != null) {
      heroMessage = 'Next: ${next.name} at ${next.timeLabel}';
    } else {
      heroMessage = 'Some doses are still pending.';
    }

    final initial = app.userName.isEmpty ? '?' : app.userName.trim()[0].toUpperCase();
    final dateText =
        '${_weekdays[now.weekday - 1]}, ${now.day} ${_months[now.month - 1]}';

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Palette.marigold,
        foregroundColor: Palette.ink,
        elevation: 4,
        icon: const Icon(Icons.add_rounded, size: 28),
        label: const Text('Add medicine',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const AddMedicineScreen())),
      ),
      body: Backdrop(
        child: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: Palette.teal,
                            child: Text(initial,
                                style: const TextStyle(
                                    fontSize: 23,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Assalam o Alaikum,',
                                    style: TextStyle(fontSize: 15, color: Palette.inkSoft)),
                                Text(app.userName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 24, fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ),
                          IconButton.filledTonal(
                            tooltip: 'Log out',
                            onPressed: _confirmLogout,
                            icon: const Icon(Icons.logout_rounded),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                    sliver: SliverToBoxAdapter(
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(20, 18, 8, 0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Palette.tealMid, Palette.teal],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Palette.teal.withOpacity(0.35),
                              blurRadius: 26,
                              offset: const Offset(0, 14),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text("Today's medicines",
                                        style: TextStyle(fontSize: 16, color: Colors.white70)),
                                    const SizedBox(height: 4),
                                    Text('$taken of $total taken',
                                        style: const TextStyle(
                                            fontSize: 28,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white)),
                                    const SizedBox(height: 12),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 12,
                                        backgroundColor: Colors.white24,
                                        valueColor:
                                            const AlwaysStoppedAnimation(Palette.marigold),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(heroMessage,
                                        style: const TextStyle(
                                            fontSize: 15.5,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const SizedBox(
                              width: 150,
                              child: Art('scene_home', fit: BoxFit.contain),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (due.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, i) {
                            final m = due[i];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Palette.marigold.withOpacity(0.22),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(color: Palette.marigold, width: 1.8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.alarm_rounded,
                                      size: 32, color: Palette.amberDark),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text('Time to take ${m.name} (${m.dosage})',
                                        style: const TextStyle(
                                            fontSize: 17, fontWeight: FontWeight.w700)),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                        backgroundColor: Palette.leaf,
                                        minimumSize: const Size(64, 48)),
                                    onPressed: () => _take(m),
                                    child: const Text('Taken'),
                                  ),
                                ],
                              ),
                            );
                          },
                          childCount: due.length,
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Today's schedule",
                              style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
                          Text(dateText,
                              style: const TextStyle(fontSize: 15.5, color: Palette.inkSoft)),
                          const SizedBox(height: 12),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final f in _Filter.values)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(_filterLabels[f]!),
                                      labelStyle: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: _filter == f ? Colors.white : Palette.ink,
                                      ),
                                      selected: _filter == f,
                                      selectedColor: Palette.teal,
                                      backgroundColor: Colors.white,
                                      showCheckmark: false,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 8),
                                      onSelected: (_) => setState(() => _filter = f),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                      ),
                    ),
                  ),
                  if (visible.isEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
                      sliver: SliverToBoxAdapter(
                        child: SoftCard(
                          child: Column(
                            children: [
                              const Art('pillbox', width: 190),
                              const SizedBox(height: 12),
                              Text(
                                all.isEmpty ? 'No medicines yet' : 'Nothing in this list',
                                style: const TextStyle(
                                    fontSize: 22, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                all.isEmpty
                                    ? 'Tap "Add medicine" to create your first reminder.'
                                    : 'Choose "All" to see every medicine.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 16, color: Palette.inkSoft),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, i) {
                            final m = visible[i];
                            return MedicineCard(
                              key: ValueKey(m.id),
                              medicine: m,
                              status: m.statusAt(now),
                              onTake: () => _take(m),
                              onUndo: () => app.undoTaken(m.id),
                              onDelete: () => _confirmDelete(m),
                            );
                          },
                          childCount: visible.length,
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 110)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
