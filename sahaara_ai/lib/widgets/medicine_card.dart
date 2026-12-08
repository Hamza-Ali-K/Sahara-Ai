import 'package:flutter/material.dart';

import '../models/medicine.dart';
import '../theme.dart';
import 'art.dart';

class StatusStyle {
  final Color color;
  final IconData icon;
  final String label;
  const StatusStyle(this.color, this.icon, this.label);
}

StatusStyle styleFor(DoseStatus s) {
  switch (s) {
    case DoseStatus.taken:
      return const StatusStyle(Palette.leaf, Icons.check_circle_rounded, 'Taken');
    case DoseStatus.upcoming:
      return const StatusStyle(Palette.tealMid, Icons.schedule_rounded, 'Upcoming');
    case DoseStatus.dueNow:
      return const StatusStyle(Palette.amberDark, Icons.alarm_rounded, 'Due now');
    case DoseStatus.missed:
      return const StatusStyle(Palette.coral, Icons.warning_amber_rounded, 'Missed');
  }
}

class MedicineCard extends StatelessWidget {
  final Medicine medicine;
  final DoseStatus status;
  final VoidCallback onTake;
  final VoidCallback onUndo;
  final VoidCallback onDelete;

  const MedicineCard({
    super.key,
    required this.medicine,
    required this.status,
    required this.onTake,
    required this.onUndo,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final st = styleFor(status);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: st.color.withOpacity(0.4), width: 1.6),
        boxShadow: [
          BoxShadow(
            color: Palette.teal.withOpacity(0.10),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 70,
                height: 70,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: st.color.withOpacity(0.13),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Art(medicine.type.name),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(medicine.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text('${medicine.dosage}  |  ${medicine.meal.label}',
                        style: const TextStyle(fontSize: 16, color: Palette.inkSoft)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.schedule_rounded, size: 21, color: Palette.teal),
                        const SizedBox(width: 6),
                        Text(medicine.timeLabel,
                            style: const TextStyle(
                                fontSize: 19, fontWeight: FontWeight.w700, color: Palette.teal)),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'More options',
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (v) {
                  if (v == 'delete') onDelete();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete medicine', style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ],
          ),
          if (medicine.notes.isNotEmpty) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(medicine.notes,
                  style: const TextStyle(fontSize: 15, color: Palette.inkSoft)),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: st.color.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(st.icon, size: 19, color: st.color),
                    const SizedBox(width: 6),
                    Text(st.label,
                        style: TextStyle(
                            fontSize: 15.5, fontWeight: FontWeight.w800, color: st.color)),
                  ],
                ),
              ),
              const Spacer(),
              if (status == DoseStatus.taken)
                TextButton.icon(
                  onPressed: onUndo,
                  icon: const Icon(Icons.undo_rounded),
                  label: const Text('Undo'),
                )
              else
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: Palette.leaf),
                  onPressed: onTake,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Mark as taken'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
