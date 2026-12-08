import 'dart:ui';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Snotes App',
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.scaffoldBg,
        fontFamily: 'sans-serif',
      ),
      home: const HomeScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// CENTRALIZED DESIGN CONSTANTS & HELPERS
// ---------------------------------------------------------------------------
class AppColors {
  static const Color scaffoldBg = Color(0xFFFEEFF2);
  static const Color primaryPink = Color(0xFFE84D6F);
  static const Color darkText = Color(0xFF371722);
  static const Color subText = Color(0xFF6B5A60);
  static const Color mutedText = Color(0xFF8F7E84);
  static const Color lightIconPink = Color(0xFFFF6584);

  // Priority Accents
  static const Color highPriority = Color(0xFFFF5377);
  static const Color medPriority = Color(0xFFF9A825);
  static const Color lowPriority = Color(0xFF7CB342);

  // Standard Button Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFF7E98), Color(0xFFE84D6F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppDateUtils {
  static const List<String> shortMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  static const List<String> fullMonths = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];
  static const List<String> shortWeekdays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
  static const List<String> fullWeekdays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static String formatFullDate(DateTime date) {
    return '${fullWeekdays[date.weekday - 1]}, ${date.day} ${shortMonths[date.month - 1]}, ${date.year}';
  }

  static String formatShortDate(DateTime date) {
    return '${date.day} ${shortMonths[date.month - 1]}, ${date.year}';
  }

  static String formatTime(DateTime time) {
    final hour = time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  static String formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}

// ---------------------------------------------------------------------------
// DATA MODELS
// ---------------------------------------------------------------------------
enum BlockType { image, audio, smartSelect }
enum NoteSortOption {
  lastModified('Last Modified'),
  starredFirst('Starred First'),
  lastAdded('Last Added');

  final String label;
  const NoteSortOption(this.label);
}

class MediaCardItem {
  final String id;
  BlockType type;
  int diagramIndex;

  MediaCardItem({
    required this.id,
    required this.type,
    this.diagramIndex = 0,
  });
}

class NoteItem {
  final String id;
  String title;
  String subtitle;
  String date;
  String time;
  bool isStarred;
  IconData icon;
  List<MediaCardItem> mediaCards;
  List<String> textSegments;
  final DateTime createdAt;
  DateTime lastModified;

  NoteItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.time,
    this.isStarred = false,
    this.icon = Icons.description_rounded,
    List<MediaCardItem>? mediaCards,
    List<String>? textSegments,
    DateTime? createdAt,
    DateTime? lastModified,
  })  : mediaCards = mediaCards ?? [],
        textSegments = textSegments ?? List.filled((mediaCards?.length ?? 0) + 1, ''),
        createdAt = createdAt ?? DateTime.now(),
        lastModified = lastModified ?? DateTime.now();
}

enum TaskPriority { high, medium, low }
enum CardViewState { list, choosePriority, editTask, bucketList, statistics }

class TaskItem {
  final String id;
  String title;
  String subtitle;
  String time;
  bool hasAlarm;
  bool isCompleted;
  TaskPriority priority;
  DateTime dueDate;

  TaskItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.time,
    this.hasAlarm = true,
    this.isCompleted = false,
    required this.priority,
    required this.dueDate,
  });
}

enum ItemType { task, note, journal }

class SearchableRecord {
  final String id;
  final String title;
  final String subtitle;
  final ItemType type;
  final String date;

  SearchableRecord({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    required this.date,
  });
}

// ---------------------------------------------------------------------------
// REUSABLE UI PRIMITIVES & COMPONENTS
// ---------------------------------------------------------------------------
Widget buildVibrantGlowOrb({
  required double size,
  required Color color,
  required double blurSigma,
}) {
  return ImageFiltered(
    imageFilter: ImageFilter.blur(
      sigmaX: blurSigma,
      sigmaY: blurSigma,
      tileMode: TileMode.decal,
    ),
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color,
            color.withValues(alpha: 0.5),
            Colors.transparent,
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
    ),
  );
}

class GlassContainer extends StatelessWidget {
  final Widget? child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final BorderRadius borderRadius;
  final double blurX;
  final double blurY;
  final double opacity;
  final BoxBorder? border;

  const GlassContainer({
    super.key,
    this.child,
    this.width,
    this.height,
    this.padding,
    required this.borderRadius,
    this.blurX = 16.0,
    this.blurY = 16.0,
    this.opacity = 0.24,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurX, sigmaY: blurY),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: (opacity + 0.18).clamp(0.0, 1.0)),
                Colors.white.withValues(alpha: opacity),
              ],
            ),
            border: border ??
                Border.all(
                  color: Colors.white.withValues(alpha: 0.85),
                  width: 1.3,
                ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFD67389).withValues(alpha: 0.12),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _DotPatternPainter extends CustomPainter {
  final Color color;
  _DotPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const double spacing = 18.0;

    for (double x = 12; x < 90; x += spacing) {
      for (double y = 160; y < 270; y += spacing) {
        canvas.drawCircle(Offset(x, y), 2.0, paint);
      }
    }

    for (double x = size.width - 90; x < size.width - 12; x += spacing) {
      for (double y = 460; y < 570; y += spacing) {
        canvas.drawCircle(Offset(x, y), 2.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AmbientGlowBackground extends StatelessWidget {
  final Widget child;
  const AmbientGlowBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -40,
          left: -40,
          child: buildVibrantGlowOrb(
            size: 330,
            color: const Color(0xFFFF5277).withValues(alpha: 0.85),
            blurSigma: 50,
          ),
        ),
        Positioned(
          top: 150,
          right: -70,
          child: buildVibrantGlowOrb(
            size: 340,
            color: const Color(0xFFFF2E63).withValues(alpha: 0.75),
            blurSigma: 55,
          ),
        ),
        Positioned(
          top: 400,
          left: -50,
          child: buildVibrantGlowOrb(
            size: 280,
            color: const Color(0xFFFF6584).withValues(alpha: 0.80),
            blurSigma: 45,
          ),
        ),
        Positioned(
          bottom: 120,
          right: -60,
          child: buildVibrantGlowOrb(
            size: 350,
            color: const Color(0xFFE83A63).withValues(alpha: 0.78),
            blurSigma: 55,
          ),
        ),
        Positioned(
          bottom: -30,
          left: 40,
          child: buildVibrantGlowOrb(
            size: 270,
            color: const Color(0xFFFF85A1).withValues(alpha: 0.70),
            blurSigma: 45,
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _DotPatternPainter(
              color: AppColors.primaryPink.withValues(alpha: 0.12),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class AppBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  const AppBackButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      width: 42,
      height: 42,
      borderRadius: BorderRadius.circular(14),
      blurX: 14,
      blurY: 14,
      opacity: 0.32,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap ?? () => Navigator.maybePop(context),
          child: const Center(
            child: Icon(Icons.arrow_back_rounded, color: AppColors.primaryPink, size: 22),
          ),
        ),
      ),
    );
  }
}

class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final bool hasBadge;
  final void Function(BuildContext context)? onTap;

  const GlassIconButton({
    super.key,
    required this.icon,
    this.hasBadge = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (btnContext) {
        return GlassContainer(
          width: 42,
          height: 42,
          borderRadius: BorderRadius.circular(14),
          blurX: 14,
          blurY: 14,
          opacity: 0.32,
          child: InkWell(
            onTap: onTap != null ? () => onTap!(btnContext) : null,
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, color: AppColors.primaryPink, size: 21),
                if (hasBadge)
                  Positioned(
                    top: 9,
                    right: 10,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryPink,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AppTimeWheelPicker extends StatelessWidget {
  final FixedExtentScrollController hourController;
  final FixedExtentScrollController minController;
  final int selectedHour;
  final int selectedMinute;
  final bool isAm;
  final ValueChanged<int> onHourChanged;
  final ValueChanged<int> onMinuteChanged;
  final VoidCallback onToggleAmPm;

  const AppTimeWheelPicker({
    super.key,
    required this.hourController,
    required this.minController,
    required this.selectedHour,
    required this.selectedMinute,
    required this.isAm,
    required this.onHourChanged,
    required this.onMinuteChanged,
    required this.onToggleAmPm,
  });

  Widget _buildSwipeWheel({
    required FixedExtentScrollController controller,
    required int itemCount,
    required int selectedValue,
    required ValueChanged<int> onSelectedItemChanged,
    required String Function(int) formatter,
  }) {
    return Container(
      width: 52,
      height: 94,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.85),
          width: 1.3,
        ),
      ),
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: 32,
        physics: const FixedExtentScrollPhysics(),
        perspective: 0.003,
        diameterRatio: 1.1,
        overAndUnderCenterOpacity: 0.35,
        onSelectedItemChanged: (index) {
          final mapped = (index % itemCount);
          onSelectedItemChanged(mapped);
        },
        childDelegate: ListWheelChildLoopingListDelegate(
          children: List.generate(itemCount, (index) {
            final val = formatter(index);
            final isCenter = (index == (itemCount == 12 ? selectedValue - 1 : selectedValue));

            return Center(
              child: Text(
                val,
                style: TextStyle(
                  fontSize: isCenter ? 18 : 14,
                  fontWeight: isCenter ? FontWeight.bold : FontWeight.w500,
                  color: isCenter ? AppColors.darkText : AppColors.subText,
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSwipeWheel(
          controller: hourController,
          itemCount: 12,
          selectedValue: selectedHour,
          onSelectedItemChanged: onHourChanged,
          formatter: (i) => (i + 1).toString().padLeft(2, '0'),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 5),
          child: Text(
            ':',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryPink,
            ),
          ),
        ),
        _buildSwipeWheel(
          controller: minController,
          itemCount: 60,
          selectedValue: selectedMinute,
          onSelectedItemChanged: onMinuteChanged,
          formatter: (i) => i.toString().padLeft(2, '0'),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onToggleAmPm,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 44,
            width: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: AppColors.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryPink.withValues(alpha: 0.3),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              isAm ? 'AM' : 'PM',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// HOME SCREEN
// ---------------------------------------------------------------------------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<NoteItem> notes;
  NoteSortOption _currentSortOption = NoteSortOption.lastModified;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    notes = [
      NoteItem(
        id: '1',
        title: 'Physics – Electromagnetism',
        subtitle: 'Electric current is the flow...',
        date: '3 Apr, 2026',
        time: '10:30 AM',
        isStarred: true,
        createdAt: now.subtract(const Duration(days: 4)),
        lastModified: now.subtract(const Duration(minutes: 15)),
        icon: Icons.description_rounded,
        mediaCards: [
          MediaCardItem(id: 'm1', type: BlockType.image, diagramIndex: 0),
          MediaCardItem(id: 'm2', type: BlockType.audio),
          MediaCardItem(id: 'm3', type: BlockType.image, diagramIndex: 1),
          MediaCardItem(id: 'm4', type: BlockType.image, diagramIndex: 2),
        ],
        textSegments: [
          'Electric current is the flow of electric charge through a conductor.',
          'The magnetic field around a conductor forms concentric circles.',
          'Using Right Hand Thumb Rule we can find the direction of magnetic field.',
          'Example of a solenoid and its magnetic field.',
          '',
        ],
      ),
      NoteItem(
        id: '2',
        title: 'Snote 2',
        subtitle: 'Daily thoughts and ideas',
        date: '6 Apr, 2026',
        time: '02:15 PM',
        isStarred: false,
        createdAt: now.subtract(const Duration(days: 3)),
        lastModified: now.subtract(const Duration(hours: 3)),
        icon: Icons.auto_awesome_rounded,
        textSegments: ['Brainstorming creative UI ideas and glassmorphic designs.'],
      ),
      NoteItem(
        id: '3',
        title: 'Snote 3',
        subtitle: 'Travel plan & places',
        date: '13 Apr, 2026',
        time: '09:00 AM',
        isStarred: true,
        createdAt: now.subtract(const Duration(days: 6)),
        lastModified: now.subtract(const Duration(days: 1)),
        icon: Icons.image_rounded,
        textSegments: ['Packing checklist and itinerary details.'],
      ),
      NoteItem(
        id: '4',
        title: 'Snote 4',
        subtitle: 'Voice note',
        date: '21 Apr, 2026',
        time: '06:45 PM',
        isStarred: false,
        createdAt: now.subtract(const Duration(hours: 2)),
        lastModified: now.subtract(const Duration(hours: 1)),
        icon: Icons.mic_rounded,
        mediaCards: [
          MediaCardItem(id: 'm41', type: BlockType.audio),
        ],
        textSegments: [
          'Recorded meeting recap with the product team.',
          '',
        ],
      ),
    ];
    _applySort();
  }

  void _applySort() {
    switch (_currentSortOption) {
      case NoteSortOption.lastModified:
        notes.sort((a, b) => b.lastModified.compareTo(a.lastModified));
        break;
      case NoteSortOption.starredFirst:
        notes.sort((a, b) {
          if (a.isStarred == b.isStarred) {
            return b.lastModified.compareTo(a.lastModified);
          }
          return a.isStarred ? -1 : 1;
        });
        break;
      case NoteSortOption.lastAdded:
        notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }
  }

  void _onSortOptionChanged(NoteSortOption option) {
    setState(() {
      _currentSortOption = option;
      _applySort();
    });
  }

  Map<String, String> _getDynamicGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return {'greeting': 'Good morning!', 'emoji': '☀️'};
    } else if (hour >= 12 && hour < 17) {
      return {'greeting': 'Good afternoon!', 'emoji': '👋'};
    } else if (hour >= 17 && hour < 21) {
      return {'greeting': 'Good evening!', 'emoji': '✨'};
    } else {
      return {'greeting': 'Good night!', 'emoji': '🌙'};
    }
  }

  void _openNoteEditor({NoteItem? existingNote}) async {
    final isNew = existingNote == null;
    final now = DateTime.now();
    final targetNote = existingNote ??
        NoteItem(
          id: now.millisecondsSinceEpoch.toString(),
          title: '',
          subtitle: '',
          date: AppDateUtils.formatFullDate(now),
          time: AppDateUtils.formatTime(now),
          icon: Icons.edit_note_rounded,
          mediaCards: [],
          textSegments: [''],
        );

    final result = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(
        builder: (context) => NoteEditorScreen(
          note: targetNote,
          isNew: isNew,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        if (result == 'delete') {
          notes.removeWhere((n) => n.id == targetNote.id);
        } else if (result is NoteItem) {
          result.lastModified = DateTime.now();
          final index = notes.indexWhere((n) => n.id == result.id);
          if (index != -1) {
            notes[index] = result;
          } else {
            notes.insert(0, result);
          }
          _applySort();
        }
      });
    }
  }

  void _openJournal() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const JournalScreen(),
      ),
    );
  }

  void _openTasks() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TasksScreen(),
      ),
    );
  }

  void _openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SearchScreen(),
      ),
    );
  }

  void _toggleStarred(NoteItem note) {
    setState(() {
      note.isStarred = !note.isStarred;
      note.lastModified = DateTime.now();
      _applySort();
    });
  }

  void _deleteNoteFromHome(NoteItem note) {
    setState(() {
      notes.removeWhere((n) => n.id == note.id);
    });
    _showToast('Note deleted');
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSortMenu(BuildContext buttonContext) {
    final renderBox = buttonContext.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (context) => _SortMenuOverlay(
        offset: offset,
        buttonSize: size,
        selectedOption: _currentSortOption,
        onClose: () => entry.remove(),
        onSelect: (option) {
          entry.remove();
          _onSortOptionChanged(option);
        },
      ),
    );

    Overlay.of(context).insert(entry);
  }

  void _showHomeNoteMenu(BuildContext buttonContext, NoteItem note) {
    final renderBox = buttonContext.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (context) => _HomeNoteMenuOverlay(
        offset: offset,
        buttonSize: size,
        note: note,
        onClose: () => entry.remove(),
        onDelete: () => _deleteNoteFromHome(note),
        onShowToast: _showToast,
      ),
    );

    Overlay.of(context).insert(entry);
  }

  @override
  Widget build(BuildContext context) {
    final greetingData = _getDynamicGreeting();
    final formattedDate = AppDateUtils.formatFullDate(DateTime.now());

    return Scaffold(
      body: AmbientGlowBackground(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 130, 20, 160),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTitleSection(formattedDate),
                  const SizedBox(height: 20),
                  _buildActionCardsRow(),
                  const SizedBox(height: 28),
                  _buildNotesHeader(),
                  const SizedBox(height: 14),
                  _buildNotesList(),
                ],
              ),
            ),
            Positioned(
              right: 24,
              bottom: 104,
              child: GestureDetector(
                onTap: () => _openNoteEditor(),
                child: _buildFloatingButton(),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: _buildHeaderCard(
                    greeting: greetingData['greeting']!,
                    emoji: greetingData['emoji']!,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 22,
              child: _buildGlassBottomNav(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard({required String greeting, required String emoji}) {
    return GlassContainer(
      borderRadius: BorderRadius.circular(28),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      blurX: 20,
      blurY: 20,
      opacity: 0.28,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Hi, ',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryPink,
                      ),
                    ),
                    TextSpan(
                      text: 'Niranjan',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$greeting $emoji',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.subText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const Spacer(),
          const GlassIconButton(icon: Icons.notifications_none_rounded, hasBadge: true),
          const SizedBox(width: 10),
          const GlassIconButton(icon: Icons.settings_outlined, hasBadge: false),
        ],
      ),
    );
  }

  Widget _buildTitleSection(String formattedDate) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Snotes',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              formattedDate,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.subText,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.primaryPink,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
        const Spacer(),
        GlassContainer(
          borderRadius: BorderRadius.circular(20),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          opacity: 0.28,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.calendar_month_outlined, size: 16, color: AppColors.primaryPink),
              SizedBox(width: 6),
              Text(
                'Calendar',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionCardsRow() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _openJournal,
            child: _buildActionCard(
              title: 'Journal',
              subtitle: 'Write your thoughts',
              icon: Icons.layers_rounded,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: GestureDetector(
            onTap: _openTasks,
            child: _buildActionCard(
              title: 'Tasks',
              subtitle: 'Manage your tasks',
              icon: Icons.assignment_outlined,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard({required String title, required String subtitle, required IconData icon}) {
    return GlassContainer(
      height: 175,
      borderRadius: BorderRadius.circular(26),
      padding: const EdgeInsets.all(16),
      opacity: 0.22,
      child: Stack(
        children: [
          Positioned(
            bottom: -25,
            right: -25,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFF94A8).withValues(alpha: 0.50),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: AppColors.primaryGradient,
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const Spacer(),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.subText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.90),
                    ),
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.primaryPink,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotesHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Snotes',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: AppColors.darkText,
          ),
        ),
        Builder(
          builder: (btnContext) {
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _showSortMenu(btnContext),
              child: GlassContainer(
                borderRadius: BorderRadius.circular(16),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                opacity: 0.28,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _currentSortOption.label,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.subText,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: AppColors.subText,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildNotesList() {
    return Column(
      children: notes
          .map((note) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _openNoteEditor(existingNote: note),
                  child: _buildNoteTile(note),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildNoteTile(NoteItem note) {
    return GlassContainer(
      borderRadius: BorderRadius.circular(20),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      opacity: 0.24,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: AppColors.primaryGradient,
            ),
            child: Icon(note.icon, color: Colors.white, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note.title.isEmpty ? 'Untitled Note' : note.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  note.subtitle.isEmpty ? 'Empty note' : note.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.subText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            note.date,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.mutedText,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _toggleStarred(note),
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Icon(
                note.isStarred ? Icons.star_rounded : Icons.star_border_rounded,
                color: note.isStarred ? const Color(0xFFEA5474) : AppColors.mutedText,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Builder(
            builder: (btnContext) {
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _showHomeNoteMenu(btnContext, note),
                child: const Padding(
                  padding: EdgeInsets.all(4.0),
                  child: Icon(Icons.more_vert_rounded, color: AppColors.subText, size: 20),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingButton() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.primaryGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPink.withValues(alpha: 0.45),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Icon(Icons.add_rounded, color: Colors.white, size: 36),
    );
  }

  Widget _buildGlassBottomNav() {
    return GlassContainer(
      borderRadius: BorderRadius.circular(32),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      blurX: 22,
      blurY: 22,
      opacity: 0.30,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home_rounded, 'Home', isSelected: true),
          _buildNavItem(Icons.search_rounded, 'Search', isSelected: false, onTap: _openSearch),
          _buildNavItem(Icons.menu_book_rounded, 'Journal', isSelected: false, onTap: _openJournal),
          _buildNavItem(Icons.check_box_outlined, 'Tasks', isSelected: false, onTap: _openTasks),
          _buildNavItem(Icons.person_outline_rounded, 'Profile', isSelected: false),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, {required bool isSelected, VoidCallback? onTap}) {
    final color = isSelected ? AppColors.primaryPink : const Color(0xFF6F5E63);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 23),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SORT & NOTE MENUS
// ---------------------------------------------------------------------------
class _SortMenuOverlay extends StatelessWidget {
  final Offset offset;
  final Size buttonSize;
  final NoteSortOption selectedOption;
  final VoidCallback onClose;
  final ValueChanged<NoteSortOption> onSelect;

  const _SortMenuOverlay({
    required this.offset,
    required this.buttonSize,
    required this.selectedOption,
    required this.onClose,
    required this.onSelect,
  });

  Widget _buildOptionItem({required IconData icon, required NoteSortOption option}) {
    final isSelected = selectedOption == option;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => onSelect(option),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? AppColors.primaryPink : AppColors.mutedText,
            ),
            const SizedBox(width: 10),
            Text(
              option.label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.primaryPink : AppColors.darkText,
              ),
            ),
            const SizedBox(width: 14),
            if (isSelected)
              const Icon(
                Icons.check_rounded,
                size: 16,
                color: AppColors.primaryPink,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            child: const SizedBox.expand(),
          ),
        ),
        Positioned(
          top: offset.dy + buttonSize.height + 4,
          right: MediaQuery.of(context).size.width - (offset.dx + buttonSize.width),
          child: Material(
            color: Colors.transparent,
            child: GlassContainer(
              borderRadius: BorderRadius.circular(22),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              blurX: 20,
              blurY: 20,
              opacity: 0.38,
              child: IntrinsicWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildOptionItem(icon: Icons.update_rounded, option: NoteSortOption.lastModified),
                    _buildMenuDivider(),
                    _buildOptionItem(icon: Icons.star_rounded, option: NoteSortOption.starredFirst),
                    _buildMenuDivider(),
                    _buildOptionItem(icon: Icons.history_rounded, option: NoteSortOption.lastAdded),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeNoteMenuOverlay extends StatefulWidget {
  final Offset offset;
  final Size buttonSize;
  final NoteItem note;
  final VoidCallback onClose;
  final VoidCallback onDelete;
  final void Function(String message) onShowToast;

  const _HomeNoteMenuOverlay({
    required this.offset,
    required this.buttonSize,
    required this.note,
    required this.onClose,
    required this.onDelete,
    required this.onShowToast,
  });

  @override
  State<_HomeNoteMenuOverlay> createState() => _HomeNoteMenuOverlayState();
}

class _HomeNoteMenuOverlayState extends State<_HomeNoteMenuOverlay> {
  String _currentSubmenu = 'none';

  Widget _buildPopupItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = AppColors.darkText,
    bool hasTrailingArrow = false,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            if (hasTrailingArrow) ...[
              const SizedBox(width: 16),
              const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.mutedText),
            ] else
              const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final noteTitle = widget.note.title.isEmpty ? 'Note' : widget.note.title;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onClose,
            child: const SizedBox.expand(),
          ),
        ),
        Positioned(
          top: widget.offset.dy + widget.buttonSize.height + 4,
          right: MediaQuery.of(context).size.width - (widget.offset.dx + widget.buttonSize.width),
          child: Material(
            color: Colors.transparent,
            child: GlassContainer(
              borderRadius: BorderRadius.circular(22),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              blurX: 20,
              blurY: 20,
              opacity: 0.38,
              child: IntrinsicWidth(
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeInOut,
                  child: Builder(
                    builder: (context) {
                      if (_currentSubmenu == 'none') {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildPopupItem(
                              icon: Icons.share_outlined,
                              label: 'Share',
                              hasTrailingArrow: true,
                              onTap: () => setState(() => _currentSubmenu = 'share'),
                            ),
                            _buildMenuDivider(),
                            _buildPopupItem(
                              icon: Icons.save_outlined,
                              label: 'Save',
                              hasTrailingArrow: true,
                              onTap: () => setState(() => _currentSubmenu = 'save'),
                            ),
                            _buildMenuDivider(),
                            _buildPopupItem(
                              icon: Icons.delete_outline_rounded,
                              label: 'Delete',
                              color: AppColors.primaryPink,
                              onTap: () {
                                widget.onClose();
                                widget.onDelete();
                              },
                            ),
                          ],
                        );
                      } else if (_currentSubmenu == 'share') {
                        return _buildExportSubmenu(
                          titlePrefix: 'Share',
                          noteTitle: noteTitle,
                          onBack: () => setState(() => _currentSubmenu = 'none'),
                          onSelectFormat: (format) {
                            widget.onClose();
                            widget.onShowToast('Sharing "$noteTitle" as $format');
                          },
                        );
                      } else {
                        return _buildExportSubmenu(
                          titlePrefix: 'Save',
                          noteTitle: noteTitle,
                          onBack: () => setState(() => _currentSubmenu = 'none'),
                          onSelectFormat: (format) {
                            widget.onClose();
                            widget.onShowToast('Saved "$noteTitle" as $format');
                          },
                        );
                      }
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExportSubmenu({
    required String titlePrefix,
    required String noteTitle,
    required VoidCallback onBack,
    required void Function(String format) onSelectFormat,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onBack,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.arrow_back_ios_new_rounded, size: 13, color: AppColors.mutedText),
                SizedBox(width: 6),
                Text(
                  'Back',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.subText,
                  ),
                ),
              ],
            ),
          ),
        ),
        _buildMenuDivider(),
        _buildPopupItem(
          icon: Icons.image_outlined,
          label: '$titlePrefix as image',
          onTap: () => onSelectFormat('image'),
        ),
        _buildMenuDivider(),
        _buildPopupItem(
          icon: Icons.description_outlined,
          label: '$titlePrefix as .txt',
          onTap: () => onSelectFormat('.txt'),
        ),
        _buildMenuDivider(),
        _buildPopupItem(
          icon: Icons.picture_as_pdf_outlined,
          label: '$titlePrefix as .pdf',
          onTap: () => onSelectFormat('.pdf'),
        ),
      ],
    );
  }
}

Widget _buildMenuDivider() {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    height: 1,
    color: AppColors.primaryPink.withValues(alpha: 0.15),
  );
}

// ---------------------------------------------------------------------------
// NOTE EDITOR SCREEN
// ---------------------------------------------------------------------------
class NoteEditorScreen extends StatefulWidget {
  final NoteItem note;
  final bool isNew;

  const NoteEditorScreen({super.key, required this.note, this.isNew = false});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late TextEditingController _titleController;
  late bool _isStarred;
  late List<MediaCardItem> _mediaCards;
  late List<TextEditingController> _textControllers;
  bool _isEdited = false;
  int _diagramCounter = 0;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note.title);
    _isStarred = widget.note.isStarred;

    _mediaCards = widget.note.mediaCards
        .map((m) => MediaCardItem(id: m.id, type: m.type, diagramIndex: m.diagramIndex))
        .toList();

    _textControllers = [];
    final neededSegments = _mediaCards.length + 1;
    for (int i = 0; i < neededSegments; i++) {
      final initialString = i < widget.note.textSegments.length ? widget.note.textSegments[i] : '';
      _textControllers.add(TextEditingController(text: initialString));
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    for (final c in _textControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _markEdited() {
    if (!_isEdited) {
      setState(() => _isEdited = true);
    }
  }

  void _saveAndPop() {
    final finalTitle = _titleController.text.trim().isEmpty ? 'Untitled Note' : _titleController.text.trim();
    final savedSegments = _textControllers.map((c) => c.text).toList();

    String subtitle = 'Empty note';
    for (final seg in savedSegments) {
      if (seg.trim().isNotEmpty) {
        subtitle = seg.trim().split('\n').first;
        break;
      }
    }

    widget.note.title = finalTitle;
    widget.note.subtitle = subtitle;
    widget.note.mediaCards = _mediaCards;
    widget.note.textSegments = savedSegments;
    widget.note.isStarred = _isStarred;

    if (widget.isNew || _isEdited) {
      final now = DateTime.now();
      widget.note.date = AppDateUtils.formatShortDate(now);
      widget.note.time = AppDateUtils.formatTime(now);
    }

    Navigator.pop(context, widget.note);
  }

  void _deleteNote() => Navigator.pop(context, 'delete');

  void _addCard(BlockType type) {
    _markEdited();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final card = MediaCardItem(
      id: id,
      type: type,
      diagramIndex: type == BlockType.image ? ((_diagramCounter++) % 3) : 0,
    );
    setState(() {
      _mediaCards.add(card);
      _textControllers.add(TextEditingController());
    });
  }

  void _deleteCard(int index) {
    _markEdited();
    setState(() {
      _mediaCards.removeAt(index);
      final removedText = _textControllers[index + 1].text;
      _textControllers[index].text = (_textControllers[index].text.trim().isEmpty)
          ? removedText
          : '${_textControllers[index].text}\n$removedText';
      _textControllers[index + 1].dispose();
      _textControllers.removeAt(index + 1);
    });
  }

  void _editCard(int index) {
    _markEdited();
    setState(() {
      if (_mediaCards[index].type == BlockType.image) {
        _mediaCards[index].diagramIndex = (_mediaCards[index].diagramIndex + 1) % 3;
      }
    });
  }

  void _replaceCard(int index) {
    _markEdited();
    setState(() {
      if (_mediaCards[index].type == BlockType.image) {
        _mediaCards[index].diagramIndex = (_mediaCards[index].diagramIndex + 1) % 3;
      }
    });
  }

  void _showShareMenu(BuildContext buttonContext) {
    final renderBox = buttonContext.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => entry.remove(),
              child: const SizedBox.expand(),
            ),
          ),
          Positioned(
            top: offset.dy + size.height + 6,
            right: MediaQuery.of(context).size.width - (offset.dx + size.width),
            child: Material(
              color: Colors.transparent,
              child: GlassContainer(
                borderRadius: BorderRadius.circular(22),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                blurX: 20,
                blurY: 20,
                opacity: 0.38,
                child: IntrinsicWidth(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildMenuItem(
                        icon: Icons.image_outlined,
                        label: 'Share as image',
                        onTap: () {
                          entry.remove();
                          _showToast('Sharing note as image...');
                        },
                      ),
                      _buildMenuDivider(),
                      _buildMenuItem(
                        icon: Icons.description_outlined,
                        label: 'Share as .txt',
                        onTap: () {
                          entry.remove();
                          _showToast('Sharing note as .txt...');
                        },
                      ),
                      _buildMenuDivider(),
                      _buildMenuItem(
                        icon: Icons.picture_as_pdf_outlined,
                        label: 'Share as .pdf',
                        onTap: () {
                          entry.remove();
                          _showToast('Sharing note as .pdf...');
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    Overlay.of(context).insert(entry);
  }

  void _showMoreMenu(BuildContext buttonContext) {
    final renderBox = buttonContext.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _EditorMoreMenuOverlay(
        offset: offset,
        buttonSize: size,
        onClose: () => entry.remove(),
        onDelete: _deleteNote,
        onShowToast: _showToast,
      ),
    );

    Overlay.of(context).insert(entry);
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1), behavior: SnackBarBehavior.floating),
    );
  }

  static Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = AppColors.darkText,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 10),
            Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: color)),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: AmbientGlowBackground(
        child: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(top: 215, bottom: 110, left: 20, right: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < _textControllers.length; i++) ...[
                      _buildInlineTextField(
                        controller: _textControllers[i],
                        hintText: i == 0 ? 'Start your note from here...' : 'Write note here...',
                      ),
                      if (i < _mediaCards.length) ...[
                        const SizedBox(height: 10),
                        _buildMediaCard(_mediaCards[i], i),
                        const SizedBox(height: 10),
                      ],
                    ],
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: _buildConstantTopBar(),
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 22,
              child: _buildConstantBottomBar(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInlineTextField({required TextEditingController controller, required String hintText}) {
    return TextField(
      controller: controller,
      maxLines: null,
      onChanged: (_) => _markEdited(),
      style: const TextStyle(fontSize: 15, height: 1.45, color: AppColors.darkText, fontWeight: FontWeight.w400),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: AppColors.darkText.withValues(alpha: 0.38), fontSize: 15),
        border: InputBorder.none,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 4),
      ),
    );
  }

  Widget _buildMediaCard(MediaCardItem card, int index) {
    switch (card.type) {
      case BlockType.image:
        return GlassContainer(
          height: card.diagramIndex == 2 ? 135 : 145,
          borderRadius: BorderRadius.circular(24),
          blurX: 18,
          blurY: 18,
          opacity: 0.32,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (card.diagramIndex == 0)
                CustomPaint(
                  size: const Size(260, 90),
                  painter: _ConcentricFieldPainter(strokeColor: const Color(0xFF3F69FE)),
                )
              else if (card.diagramIndex == 1)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(260, 95),
                      painter: _ThumbRulePainter(axisColor: AppColors.darkText, curveColor: AppColors.darkText),
                    ),
                    const Positioned(
                      right: 32,
                      top: 26,
                      child: Text(
                        'Magnetic\nField',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic, fontWeight: FontWeight.w600, color: AppColors.darkText),
                      ),
                    ),
                  ],
                )
              else
                CustomPaint(
                  size: const Size(270, 75),
                  painter: _SolenoidPainter(coilColor: const Color(0xFFC8602B), fluxColor: const Color(0xFF8B8E99)),
                ),
              Positioned(
                top: 8,
                right: 8,
                child: _GlassCardDotsButton(
                  showEdit: true,
                  onEdit: () => _editCard(index),
                  onReplace: () => _replaceCard(index),
                  onDelete: () => _deleteCard(index),
                ),
              ),
            ],
          ),
        );

      case BlockType.audio:
        return _AudioPlayerCard(
          onReplace: () => _replaceCard(index),
          onDelete: () => _deleteCard(index),
        );

      case BlockType.smartSelect:
        return GlassContainer(
          borderRadius: BorderRadius.circular(18),
          padding: const EdgeInsets.all(14),
          blurX: 18,
          blurY: 18,
          opacity: 0.28,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primaryPink.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.crop_free_rounded, color: AppColors.primaryPink, size: 18),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Smart Select: Extracted text context reference.',
                  style: TextStyle(fontSize: 13.5, fontStyle: FontStyle.italic, color: AppColors.darkText, height: 1.4),
                ),
              ),
              _GlassCardDotsButton(
                showEdit: true,
                onEdit: () => _editCard(index),
                onReplace: () => _replaceCard(index),
                onDelete: () => _deleteCard(index),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildConstantTopBar() {
    final now = DateTime.now();
    final displayDate = (widget.isNew || _isEdited) ? AppDateUtils.formatShortDate(now) : widget.note.date;
    final displayTime = (widget.isNew || _isEdited) ? AppDateUtils.formatTime(now) : widget.note.time;

    return GlassContainer(
      borderRadius: BorderRadius.circular(26),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      blurX: 20,
      blurY: 20,
      opacity: 0.35,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              GlassIconButton(
                icon: Icons.arrow_back,
                onTap: (ctx) => _saveAndPop(),
              ),
              const Spacer(),
              GlassIconButton(
                icon: _isStarred ? Icons.star_rounded : Icons.star_border_rounded,
                onTap: (ctx) {
                  _markEdited();
                  setState(() => _isStarred = !_isStarred);
                },
              ),
              const SizedBox(width: 8),
              GlassIconButton(
                icon: Icons.file_upload_outlined,
                onTap: (ctx) => _showShareMenu(ctx),
              ),
              const SizedBox(width: 8),
              GlassIconButton(
                icon: Icons.more_vert,
                onTap: (ctx) => _showMoreMenu(ctx),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _titleController,
            onChanged: (_) => _markEdited(),
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: -0.4, color: AppColors.darkText),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.zero,
              border: InputBorder.none,
              hintText: widget.isNew ? 'Title...' : 'Untitled Note',
              hintStyle: TextStyle(color: AppColors.subText.withValues(alpha: 0.6), fontSize: 21),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 44,
            height: 3.5,
            decoration: BoxDecoration(color: AppColors.primaryPink, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 8),
          Text(
            '$displayDate   •   $displayTime',
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AppColors.subText),
          ),
        ],
      ),
    );
  }

  Widget _buildConstantBottomBar() {
    return GlassContainer(
      borderRadius: BorderRadius.circular(26),
      padding: const EdgeInsets.symmetric(vertical: 12),
      blurX: 22,
      blurY: 22,
      opacity: 0.38,
      child: Row(
        children: [
          Expanded(
            child: _ToolbarItem(icon: Icons.image_outlined, label: 'Image', onTap: () => _addCard(BlockType.image)),
          ),
          Container(width: 1, height: 28, color: AppColors.primaryPink.withValues(alpha: 0.22)),
          Expanded(
            child: _ToolbarItem(icon: Icons.crop_free_rounded, label: 'Smart Select', onTap: () => _addCard(BlockType.smartSelect)),
          ),
          Container(width: 1, height: 28, color: AppColors.primaryPink.withValues(alpha: 0.22)),
          Expanded(
            child: _ToolbarItem(icon: Icons.mic_none_outlined, label: 'Audio', onTap: () => _addCard(BlockType.audio)),
          ),
        ],
      ),
    );
  }
}

class _EditorMoreMenuOverlay extends StatefulWidget {
  final Offset offset;
  final Size buttonSize;
  final VoidCallback onClose;
  final VoidCallback onDelete;
  final void Function(String message) onShowToast;

  const _EditorMoreMenuOverlay({
    required this.offset,
    required this.buttonSize,
    required this.onClose,
    required this.onDelete,
    required this.onShowToast,
  });

  @override
  State<_EditorMoreMenuOverlay> createState() => _EditorMoreMenuOverlayState();
}

class _EditorMoreMenuOverlayState extends State<_EditorMoreMenuOverlay> {
  bool _inSaveSubmenu = false;

  Widget _buildPopupItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = AppColors.darkText,
    bool hasTrailingArrow = false,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 10),
            Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: color)),
            if (hasTrailingArrow) ...[
              const SizedBox(width: 16),
              const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.mutedText),
            ] else
              const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: widget.onClose, child: const SizedBox.expand()),
        ),
        Positioned(
          top: widget.offset.dy + widget.buttonSize.height + 6,
          right: MediaQuery.of(context).size.width - (widget.offset.dx + widget.buttonSize.width),
          child: Material(
            color: Colors.transparent,
            child: GlassContainer(
              borderRadius: BorderRadius.circular(22),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              blurX: 20,
              blurY: 20,
              opacity: 0.38,
              child: IntrinsicWidth(
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeInOut,
                  child: !_inSaveSubmenu
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildPopupItem(
                              icon: Icons.save_outlined,
                              label: 'Save',
                              hasTrailingArrow: true,
                              onTap: () => setState(() => _inSaveSubmenu = true),
                            ),
                            _buildMenuDivider(),
                            _buildPopupItem(
                              icon: Icons.delete_outline_rounded,
                              label: 'Delete',
                              color: AppColors.primaryPink,
                              onTap: () {
                                widget.onClose();
                                widget.onDelete();
                              },
                            ),
                          ],
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => setState(() => _inSaveSubmenu = false),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.arrow_back_ios_new_rounded, size: 13, color: AppColors.mutedText),
                                    SizedBox(width: 6),
                                    Text('Back', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.subText)),
                                  ],
                                ),
                              ),
                            ),
                            _buildMenuDivider(),
                            _buildPopupItem(
                              icon: Icons.image_outlined,
                              label: 'Save as image',
                              onTap: () {
                                widget.onClose();
                                widget.onShowToast('Saved as image');
                              },
                            ),
                            _buildMenuDivider(),
                            _buildPopupItem(
                              icon: Icons.description_outlined,
                              label: 'Save as .txt',
                              onTap: () {
                                widget.onClose();
                                widget.onShowToast('Saved as .txt');
                              },
                            ),
                            _buildMenuDivider(),
                            _buildPopupItem(
                              icon: Icons.picture_as_pdf_outlined,
                              label: 'Save as .pdf',
                              onTap: () {
                                widget.onClose();
                                widget.onShowToast('Saved as .pdf');
                              },
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GlassCardDotsButton extends StatelessWidget {
  final bool showEdit;
  final VoidCallback? onEdit;
  final VoidCallback onReplace;
  final VoidCallback onDelete;

  const _GlassCardDotsButton({
    required this.showEdit,
    this.onEdit,
    required this.onReplace,
    required this.onDelete,
  });

  void _showAnchoredMenu(BuildContext context) {
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    late OverlayEntry overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (ctx) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => overlayEntry.remove(), child: const SizedBox.expand()),
            ),
            Positioned(
              top: offset.dy + size.height + 4,
              right: MediaQuery.of(context).size.width - (offset.dx + size.width),
              child: Material(
                color: Colors.transparent,
                child: GlassContainer(
                  borderRadius: BorderRadius.circular(20),
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                  blurX: 20,
                  blurY: 20,
                  opacity: 0.38,
                  child: IntrinsicWidth(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (showEdit) ...[
                          _buildMenuItem(
                            icon: Icons.edit_outlined,
                            label: 'Edit',
                            color: AppColors.darkText,
                            onTap: () {
                              overlayEntry.remove();
                              onEdit?.call();
                            },
                          ),
                          _buildMenuDivider(),
                        ],
                        _buildMenuItem(
                          icon: Icons.sync_rounded,
                          label: 'Replace',
                          color: AppColors.darkText,
                          onTap: () {
                            overlayEntry.remove();
                            onReplace();
                          },
                        ),
                        _buildMenuDivider(),
                        _buildMenuItem(
                          icon: Icons.delete_outline_rounded,
                          label: 'Delete',
                          color: AppColors.primaryPink,
                          onTap: () {
                            overlayEntry.remove();
                            onDelete();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(overlayEntry);
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 10),
            Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: color)),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _showAnchoredMenu(context),
      child: const Padding(
        padding: EdgeInsets.all(4),
        child: Icon(Icons.more_vert, size: 20, color: AppColors.mutedText),
      ),
    );
  }
}

class _AudioPlayerCard extends StatefulWidget {
  final VoidCallback onReplace;
  final VoidCallback onDelete;

  const _AudioPlayerCard({required this.onReplace, required this.onDelete});

  @override
  State<_AudioPlayerCard> createState() => _AudioPlayerCardState();
}

class _AudioPlayerCardState extends State<_AudioPlayerCard> {
  bool isPlaying = false;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      blurX: 18,
      blurY: 18,
      opacity: 0.32,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => setState(() => isPlaying = !isPlaying),
            child: Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
                boxShadow: [BoxShadow(color: Color(0x40E84D6F), blurRadius: 10, offset: Offset(0, 4))],
              ),
              child: Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 28,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  2, 4, 3, 7, 10, 16, 22, 14, 8, 12, 18, 10, 4, 7, 12, 20, 14,
                  8, 16, 24, 15, 10, 17, 21, 14, 8, 6, 12, 18, 15, 9, 5, 2
                ].map((h) => _WaveformBar(height: isPlaying ? (h * 1.15).clamp(3.0, 26.0) : h.toDouble())).toList(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            isPlaying ? '00:18' : '00:45',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.subText),
          ),
          const SizedBox(width: 4),
          _GlassCardDotsButton(showEdit: false, onReplace: widget.onReplace, onDelete: widget.onDelete),
        ],
      ),
    );
  }
}

class _WaveformBar extends StatelessWidget {
  final double height;
  const _WaveformBar({required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 2.2,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.primaryPink.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(1.5),
      ),
    );
  }
}

class _ToolbarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ToolbarItem({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primaryPink, size: 23),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.darkText),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// DIAGRAM PAINTERS
// ---------------------------------------------------------------------------
class _ConcentricFieldPainter extends CustomPainter {
  final Color strokeColor;
  _ConcentricFieldPainter({required this.strokeColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = strokeColor.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final rodPaint = Paint()
      ..color = const Color(0xFF70737E)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(15, size.height / 2), Offset(size.width - 25, size.height / 2), rodPaint);

    final arrowPaint = Paint()..color = Colors.red..strokeWidth = 1.8;
    canvas.drawLine(Offset(35, size.height / 2 - 14), Offset(65, size.height / 2 - 14), arrowPaint);

    canvas.drawOval(Rect.fromCenter(center: Offset(size.width * 0.38, size.height / 2), width: 44, height: 75), paint);
    canvas.drawOval(Rect.fromCenter(center: Offset(size.width * 0.38, size.height / 2), width: 78, height: 100), paint);
    canvas.drawOval(Rect.fromCenter(center: Offset(size.width * 0.65, size.height / 2), width: 44, height: 75), paint);
    canvas.drawOval(Rect.fromCenter(center: Offset(size.width * 0.65, size.height / 2), width: 78, height: 100), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ThumbRulePainter extends CustomPainter {
  final Color axisColor;
  final Color curveColor;

  _ThumbRulePainter({required this.axisColor, required this.curveColor});

  @override
  void paint(Canvas canvas, Size size) {
    final axisPaint = Paint()..color = axisColor..strokeWidth = 2.2;
    canvas.drawLine(Offset(size.width * 0.38, 12), Offset(size.width * 0.38, size.height - 12), axisPaint);

    final ringPaint = Paint()..color = curveColor.withValues(alpha: 0.8)..style = PaintingStyle.stroke..strokeWidth = 1.5;
    canvas.drawOval(Rect.fromCenter(center: Offset(size.width * 0.38, size.height / 2), width: 170, height: 48), ringPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(size.width * 0.38, size.height / 2), width: 110, height: 32), ringPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(size.width * 0.38, size.height / 2), width: 55, height: 16), ringPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SolenoidPainter extends CustomPainter {
  final Color coilColor;
  final Color fluxColor;

  _SolenoidPainter({required this.coilColor, required this.fluxColor});

  @override
  void paint(Canvas canvas, Size size) {
    final coilPaint = Paint()
      ..color = coilColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    final centerY = size.height / 2;
    const double startX = 65.0;
    const double coilSpacing = 12.0;

    for (int i = 0; i < 12; i++) {
      final x = startX + (i * coilSpacing);
      canvas.drawArc(Rect.fromCenter(center: Offset(x, centerY), width: 14, height: 44), -1.3, 2.6, false, coilPaint);
    }

    final fluxPaint = Paint()..color = fluxColor.withValues(alpha: 0.5)..style = PaintingStyle.stroke..strokeWidth = 1.2;
    canvas.drawLine(Offset(15, centerY), Offset(size.width - 15, centerY), fluxPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RuledLinesPainter extends CustomPainter {
  final Color lineColor;
  final double lineHeight;

  _RuledLinesPainter({required this.lineColor, required this.lineHeight});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = lineColor..strokeWidth = 1.0;
    double y = lineHeight;
    while (y < size.height) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      y += lineHeight;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// JOURNAL SCREEN
// ---------------------------------------------------------------------------
class MoodItem {
  final String label;
  final String emoji;
  const MoodItem({required this.label, required this.emoji});
}

const List<MoodItem> _availableMoods = [
  MoodItem(label: 'Happy', emoji: '😊'),
  MoodItem(label: 'Sad', emoji: '😢'),
  MoodItem(label: 'Productive', emoji: '⚡'),
  MoodItem(label: 'Lazy', emoji: '😴'),
];

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  late final DateTime _today;
  late DateTime _selectedDate;
  late DateTime _visibleMonthDate;

  late final PageController _pageController;
  static const int _initialPage = 10000;
  late final DateTime _baseAnchorDate;

  final GlobalKey _monthSelectorKey = GlobalKey();
  final GlobalKey _reminderSelectorKey = GlobalKey();
  final GlobalKey _moodSelectorKey = GlobalKey();

  TimeOfDay? _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  final Map<String, String> _journalEntries = {};
  final Map<String, String> _dateMoods = {};
  late final TextEditingController _journalController;

  String _dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  bool _hasEntry(DateTime date) {
    final text = _journalEntries[_dateKey(date)];
    return text != null && text.trim().isNotEmpty;
  }

  String? _getMoodForDate(DateTime date) => _dateMoods[_dateKey(date)];

  String _getMoodEmoji(String mood) {
    final match = _availableMoods.firstWhere(
      (m) => m.label.toLowerCase() == mood.toLowerCase(),
      orElse: () => const MoodItem(label: 'Happy', emoji: '😊'),
    );
    return match.emoji;
  }

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _today = DateTime(now.year, now.month, now.day);
    _selectedDate = _today;
    _visibleMonthDate = _today;
    _journalController = TextEditingController(text: '');

    _baseAnchorDate = _today;
    _pageController = PageController(initialPage: _initialPage, viewportFraction: 0.138);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _journalController.dispose();
    super.dispose();
  }

  DateTime _getDateForPage(int pageIndex) {
    return _baseAnchorDate.add(Duration(days: pageIndex - _initialPage));
  }

  int _getPageForDate(DateTime targetDate) {
    return _initialPage + targetDate.difference(_baseAnchorDate).inDays;
  }

  void _onDateTapped(DateTime date) {
    final targetPage = _getPageForDate(date);
    setState(() {
      _selectedDate = date;
      _visibleMonthDate = date;
      _journalController.text = _journalEntries[_dateKey(date)] ?? '';
    });

    if (_pageController.hasClients) {
      _pageController.animateToPage(targetPage, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  void _jumpToDate(DateTime targetDate) {
    final targetPage = _getPageForDate(targetDate);
    setState(() {
      _selectedDate = targetDate;
      _visibleMonthDate = targetDate;
      _journalController.text = _journalEntries[_dateKey(targetDate)] ?? '';
    });

    if (_pageController.hasClients) {
      _pageController.animateToPage(targetPage, duration: const Duration(milliseconds: 320), curve: Curves.easeInOut);
    }
  }

  void _showMonthYearPicker() {
    final renderBox = _monthSelectorKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => entry.remove(), child: const SizedBox.expand()),
          ),
          Positioned(
            top: offset.dy + size.height + 8,
            left: offset.dx,
            child: Material(
              color: Colors.transparent,
              child: _MonthYearPickerOverlay(
                initialDate: _selectedDate,
                onDateSelected: (chosenDate) {
                  entry.remove();
                  _jumpToDate(chosenDate);
                },
              ),
            ),
          ),
        ],
      ),
    );
    Overlay.of(context).insert(entry);
  }

  void _showReminderPicker() {
    final renderBox = _reminderSelectorKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => entry.remove(), child: const SizedBox.expand()),
          ),
          Positioned(
            top: offset.dy + size.height + 8,
            right: 18,
            child: Material(
              color: Colors.transparent,
              child: _ReminderPickerOverlay(
                initialTime: _reminderTime,
                onTimeChanged: (newTime) => setState(() => _reminderTime = newTime),
              ),
            ),
          ),
        ],
      ),
    );
    Overlay.of(context).insert(entry);
  }

  void _showMoodPicker() {
    final renderBox = _moodSelectorKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => entry.remove(), child: const SizedBox.expand()),
          ),
          Positioned(
            top: offset.dy + size.height + 6,
            right: MediaQuery.of(context).size.width - (offset.dx + size.width),
            child: Material(
              color: Colors.transparent,
              child: _MoodPickerOverlay(
                currentMood: _getMoodForDate(_selectedDate),
                onMoodSelected: (chosenMood) {
                  setState(() => _dateMoods[_dateKey(_selectedDate)] = chosenMood);
                  entry.remove();
                },
              ),
            ),
          ),
        ],
      ),
    );
    Overlay.of(context).insert(entry);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AmbientGlowBackground(
        child: Stack(
          children: [
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(top: 242, left: 18, right: 18, bottom: 24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: (constraints.maxHeight - 242 - 24).clamp(0.0, double.infinity)),
                      child: IntrinsicHeight(child: _buildJournalNoteCard()),
                    ),
                  );
                },
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 12),
                      _buildCalendarCard(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final hasReminder = _reminderTime != null;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const AppBackButton(),
        Column(
          children: [
            const Text(
              'My Journal',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.darkText),
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  hasReminder ? Icons.notifications_active_rounded : Icons.notifications_off_rounded,
                  size: 14,
                  color: hasReminder ? AppColors.primaryPink.withValues(alpha: 0.85) : AppColors.subText.withValues(alpha: 0.65),
                ),
                const SizedBox(width: 4),
                Text(
                  hasReminder ? 'Reminder: ${AppDateUtils.formatTimeOfDay(_reminderTime!)}' : 'Reminder: Off',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: hasReminder ? AppColors.primaryPink.withValues(alpha: 0.85) : AppColors.subText.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ],
        ),
        InkWell(
          key: _reminderSelectorKey,
          onTap: _showReminderPicker,
          borderRadius: BorderRadius.circular(14),
          child: GlassContainer(
            width: 54,
            height: 44,
            borderRadius: BorderRadius.circular(14),
            blurX: 14,
            blurY: 14,
            opacity: 0.32,
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  hasReminder ? Icons.alarm : Icons.alarm_off,
                  size: 18,
                  color: hasReminder ? AppColors.primaryPink : AppColors.subText.withValues(alpha: 0.7),
                ),
                const SizedBox(height: 2),
                Text(
                  hasReminder ? 'Reminder' : 'Off',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 8.5,
                    color: hasReminder ? AppColors.subText : AppColors.subText.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCalendarCard() {
    final monthName = AppDateUtils.fullMonths[_visibleMonthDate.month - 1];
    final year = _visibleMonthDate.year;

    return GlassContainer(
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      blurX: 20,
      blurY: 20,
      opacity: 0.35,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: InkWell(
              key: _monthSelectorKey,
              borderRadius: BorderRadius.circular(16),
              onTap: _showMonthYearPicker,
              child: GlassContainer(
                borderRadius: BorderRadius.circular(16),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                opacity: 0.40,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$monthName $year', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.darkText)),
                    const SizedBox(width: 4),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.subText),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(maxWidth: 24),
                icon: const Icon(Icons.chevron_left_rounded, color: AppColors.subText, size: 22),
                onPressed: () => _pageController.previousPage(duration: const Duration(milliseconds: 280), curve: Curves.easeInOut),
              ),
              Expanded(
                child: SizedBox(
                  height: 68,
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (pageIndex) => setState(() => _visibleMonthDate = _getDateForPage(pageIndex)),
                    itemBuilder: (context, pageIndex) {
                      final date = _getDateForPage(pageIndex);
                      final isSelected = AppDateUtils.isSameDay(date, _selectedDate);
                      final isToday = AppDateUtils.isSameDay(date, _today);
                      final hasText = _hasEntry(date);
                      final dateMood = _getMoodForDate(date);
                      final moodEmoji = dateMood != null ? _getMoodEmoji(dateMood) : null;

                      return Center(
                        child: GestureDetector(
                          onTap: () => _onDateTapped(date),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 40,
                            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                            decoration: BoxDecoration(
                              gradient: isSelected ? AppColors.primaryGradient : null,
                              color: isSelected ? null : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                              border: (isToday && !isSelected) ? Border.all(color: AppColors.primaryPink, width: 1.5) : null,
                              boxShadow: isSelected
                                  ? [BoxShadow(color: AppColors.primaryPink.withValues(alpha: 0.35), blurRadius: 8, offset: const Offset(0, 4))]
                                  : null,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  AppDateUtils.shortWeekdays[date.weekday - 1],
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected ? Colors.white70 : (isToday ? AppColors.primaryPink : AppColors.subText),
                                  ),
                                ),
                                const SizedBox(height: 1),
                                SizedBox(
                                  height: 14,
                                  child: Center(
                                    child: moodEmoji != null ? Text(moodEmoji, style: const TextStyle(fontSize: 10)) : const SizedBox.shrink(),
                                  ),
                                ),
                                Text(
                                  '${date.day}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white : (isToday ? AppColors.primaryPink : AppColors.darkText),
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Container(
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: hasText ? (isSelected ? Colors.white : AppColors.primaryPink) : Colors.transparent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(maxWidth: 24),
                icon: const Icon(Icons.chevron_right_rounded, color: AppColors.subText, size: 22),
                onPressed: () => _pageController.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeInOut),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildJournalNoteCard() {
    final weekdayName = AppDateUtils.fullWeekdays[_selectedDate.weekday - 1];
    final monthName = AppDateUtils.fullMonths[_selectedDate.month - 1];
    final formattedDateText = '$weekdayName, ${_selectedDate.day} $monthName ${_selectedDate.year}';
    final currentMood = _getMoodForDate(_selectedDate);
    final moodEmoji = currentMood != null ? _getMoodEmoji(currentMood) : null;

    return GlassContainer(
      borderRadius: BorderRadius.circular(28),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
      blurX: 20,
      blurY: 20,
      opacity: 0.34,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month_rounded, size: 18, color: AppColors.primaryPink),
              const SizedBox(width: 8),
              Text(formattedDateText, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.darkText)),
              const Spacer(),
              InkWell(
                key: _moodSelectorKey,
                onTap: _showMoodPicker,
                borderRadius: BorderRadius.circular(16),
                child: GlassContainer(
                  borderRadius: BorderRadius.circular(16),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  opacity: 0.40,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (moodEmoji != null) ...[
                        Text(moodEmoji, style: const TextStyle(fontSize: 14)),
                        const SizedBox(width: 5),
                      ] else ...[
                        const Icon(Icons.sentiment_satisfied_alt_rounded, size: 16, color: AppColors.primaryPink),
                        const SizedBox(width: 5),
                      ],
                      Text(currentMood ?? 'Set Mood', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.darkText)),
                      const SizedBox(width: 2),
                      const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.subText),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _RuledLinesPainter(
                      lineColor: AppColors.primaryPink.withValues(alpha: 0.12),
                      lineHeight: 28.0,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 90),
                  child: TextField(
                    controller: _journalController,
                    maxLines: null,
                    minLines: 12,
                    onChanged: (val) => setState(() => _journalEntries[_dateKey(_selectedDate)] = val),
                    style: const TextStyle(fontSize: 14.5, height: 1.93, color: AppColors.darkText, fontWeight: FontWeight.w400),
                    decoration: const InputDecoration(
                      hintText: 'Start writing your thoughts...',
                      hintStyle: TextStyle(color: Color(0xFFB5A6AB), fontSize: 14.5),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: SizedBox(
                    width: 90,
                    height: 110,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Positioned(
                          top: 40,
                          left: 10,
                          child: Icon(Icons.auto_awesome, size: 13, color: AppColors.primaryPink.withValues(alpha: 0.5)),
                        ),
                        Positioned(
                          bottom: 45,
                          left: 20,
                          child: Icon(Icons.star_rounded, size: 9, color: AppColors.primaryPink.withValues(alpha: 0.4)),
                        ),
                        Positioned(
                          top: 0,
                          right: 8,
                          child: Transform.rotate(
                            angle: 0.28,
                            child: Icon(Icons.draw_rounded, size: 74, color: const Color(0xFFFF8FA3).withValues(alpha: 0.85)),
                          ),
                        ),
                        Container(
                          width: 48,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.40),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.primaryPink.withValues(alpha: 0.50), width: 1.4),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                bottom: 4,
                                child: Container(
                                  width: 36,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(colors: [Color(0xFFFF6289), Color(0xFFDC2857)]),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 2,
                                child: Container(
                                  width: 18,
                                  height: 5,
                                  decoration: BoxDecoration(color: const Color(0xFFDC2857), borderRadius: BorderRadius.circular(3)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodPickerOverlay extends StatelessWidget {
  final String? currentMood;
  final ValueChanged<String> onMoodSelected;

  const _MoodPickerOverlay({required this.currentMood, required this.onMoodSelected});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      width: 170,
      borderRadius: BorderRadius.circular(20),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      blurX: 20,
      blurY: 20,
      opacity: 0.45,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: _availableMoods.map((mood) {
          final isSelected = currentMood != null && mood.label.toLowerCase() == currentMood!.toLowerCase();

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: InkWell(
              onTap: () => onMoodSelected(mood.label),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: isSelected ? AppColors.primaryGradient : null,
                  color: isSelected ? null : Colors.white.withValues(alpha: 0.22),
                  border: isSelected ? null : Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.0),
                ),
                child: Row(
                  children: [
                    Text(mood.emoji, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Text(
                      mood.label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        color: isSelected ? Colors.white : AppColors.darkText,
                      ),
                    ),
                    const Spacer(),
                    if (isSelected) const Icon(Icons.check_rounded, size: 16, color: Colors.white),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ReminderPickerOverlay extends StatefulWidget {
  final TimeOfDay? initialTime;
  final ValueChanged<TimeOfDay?> onTimeChanged;

  const _ReminderPickerOverlay({required this.initialTime, required this.onTimeChanged});

  @override
  State<_ReminderPickerOverlay> createState() => _ReminderPickerOverlayState();
}

class _ReminderPickerOverlayState extends State<_ReminderPickerOverlay> {
  late int _selectedHour;
  late int _selectedMinute;
  late bool _isAm;
  late bool _isEnabled;

  late final FixedExtentScrollController _hourScrollController;
  late final FixedExtentScrollController _minScrollController;

  @override
  void initState() {
    super.initState();
    final time = widget.initialTime ?? const TimeOfDay(hour: 20, minute: 0);
    _isEnabled = widget.initialTime != null;
    _selectedHour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    _selectedMinute = time.minute;
    _isAm = time.period == DayPeriod.am;

    _hourScrollController = FixedExtentScrollController(initialItem: (_selectedHour - 1) + 1200);
    _minScrollController = FixedExtentScrollController(initialItem: _selectedMinute + 6000);
  }

  @override
  void dispose() {
    _hourScrollController.dispose();
    _minScrollController.dispose();
    super.dispose();
  }

  void _notifyChange() {
    if (!_isEnabled) {
      widget.onTimeChanged(null);
      return;
    }
    int hr = _selectedHour;
    if (_isAm) {
      if (hr == 12) hr = 0;
    } else {
      if (hr != 12) hr += 12;
    }
    widget.onTimeChanged(TimeOfDay(hour: hr, minute: _selectedMinute));
  }

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      width: 250,
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      blurX: 20,
      blurY: 20,
      opacity: 0.42,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            children: [
              Icon(Icons.alarm, size: 16, color: AppColors.primaryPink),
              SizedBox(width: 6),
              Text('Set Reminder', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.darkText)),
            ],
          ),
          const SizedBox(height: 12),
          AppTimeWheelPicker(
            hourController: _hourScrollController,
            minController: _minScrollController,
            selectedHour: _selectedHour,
            selectedMinute: _selectedMinute,
            isAm: _isAm,
            onHourChanged: (index) {
              setState(() {
                _selectedHour = index + 1;
                _isEnabled = true;
              });
              _notifyChange();
            },
            onMinuteChanged: (index) {
              setState(() {
                _selectedMinute = index;
                _isEnabled = true;
              });
              _notifyChange();
            },
            onToggleAmPm: () {
              setState(() {
                _isEnabled = true;
                _isAm = !_isAm;
              });
              _notifyChange();
            },
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () {
              setState(() => _isEnabled = !_isEnabled);
              _notifyChange();
            },
            child: Container(
              height: 38,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 1.2),
              ),
              child: Stack(
                children: [
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeInOut,
                    alignment: _isEnabled ? const Alignment(-0.65, 0.0) : const Alignment(0.65, 0.0),
                    child: Text(
                      _isEnabled ? 'Reminder On' : 'Reminder Off',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: _isEnabled ? AppColors.darkText : AppColors.subText,
                      ),
                    ),
                  ),
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeInOut,
                    alignment: _isEnabled ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: _isEnabled ? AppColors.primaryGradient : null,
                        color: _isEnabled ? null : Colors.white.withValues(alpha: 0.7),
                        boxShadow: [
                          BoxShadow(
                            color: (_isEnabled ? AppColors.primaryPink : Colors.black12).withValues(alpha: 0.25),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        _isEnabled ? Icons.notifications_active_rounded : Icons.notifications_off_rounded,
                        size: 16,
                        color: _isEnabled ? Colors.white : AppColors.subText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// MONTH/YEAR PICKER OVERLAY
// ---------------------------------------------------------------------------
enum _PickerView { months, days }

class _MonthYearPickerOverlay extends StatefulWidget {
  final DateTime initialDate;
  final ValueChanged<DateTime> onDateSelected;

  const _MonthYearPickerOverlay({required this.initialDate, required this.onDateSelected});

  @override
  State<_MonthYearPickerOverlay> createState() => _MonthYearPickerOverlayState();
}

class _MonthYearPickerOverlayState extends State<_MonthYearPickerOverlay> {
  _PickerView _currentView = _PickerView.months;
  late int _displayYear;
  late int _selectedMonth;
  late final DateTime _today;

  static const List<String> _weekHeaders = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _today = DateTime(now.year, now.month, now.day);
    _displayYear = widget.initialDate.year;
    _selectedMonth = widget.initialDate.month;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeInOut,
      child: GlassContainer(
        width: 280,
        borderRadius: BorderRadius.circular(22),
        padding: const EdgeInsets.all(14),
        blurX: 20,
        blurY: 20,
        opacity: 0.40,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
          child: _currentView == _PickerView.months ? _buildMonthsView() : _buildDaysView(),
        ),
      ),
    );
  }

  Widget _buildMonthsView() {
    return Column(
      key: const ValueKey('months_view'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.chevron_left_rounded, color: AppColors.primaryPink, size: 22),
              onPressed: () => setState(() => _displayYear--),
            ),
            Text('$_displayYear', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.darkText)),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.chevron_right_rounded, color: AppColors.primaryPink, size: 22),
              onPressed: () => setState(() => _displayYear++),
            ),
          ],
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 12,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: 1.8,
          ),
          itemBuilder: (context, index) {
            final monthNum = index + 1;
            final isChosen = (_displayYear == widget.initialDate.year && monthNum == widget.initialDate.month);
            final isCurrentMonth = (_displayYear == _today.year && monthNum == _today.month);

            return GestureDetector(
              onTap: () => setState(() {
                _selectedMonth = monthNum;
                _currentView = _PickerView.days;
              }),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: isChosen ? AppColors.primaryGradient : null,
                  color: isChosen ? null : (isCurrentMonth ? Colors.white.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.25)),
                  border: (!isChosen && isCurrentMonth) ? Border.all(color: AppColors.primaryPink, width: 1.5) : null,
                ),
                child: Text(
                  AppDateUtils.shortMonths[index],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: (isChosen || isCurrentMonth) ? FontWeight.bold : FontWeight.w600,
                    color: isChosen ? Colors.white : (isCurrentMonth ? AppColors.primaryPink : AppColors.darkText),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildDaysView() {
    final firstDayOfMonth = DateTime(_displayYear, _selectedMonth, 1);
    final daysInMonth = DateUtils.getDaysInMonth(_displayYear, _selectedMonth);
    final leadingEmptyCells = firstDayOfMonth.weekday - 1;
    final totalCells = leadingEmptyCells + daysInMonth;

    return Column(
      key: const ValueKey('days_view'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.arrow_back_rounded, color: AppColors.primaryPink, size: 20),
              onPressed: () => setState(() => _currentView = _PickerView.months),
            ),
            Text('${AppDateUtils.shortMonths[_selectedMonth - 1]} $_displayYear', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.darkText)),
            const SizedBox(width: 32),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: _weekHeaders.map((w) => SizedBox(width: 28, child: Center(child: Text(w, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.subText))))).toList(),
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalCells,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            childAspectRatio: 1.0,
          ),
          itemBuilder: (context, index) {
            if (index < leadingEmptyCells) return const SizedBox.shrink();

            final dayNumber = index - leadingEmptyCells + 1;
            final cellDate = DateTime(_displayYear, _selectedMonth, dayNumber);
            final isSelected = cellDate.year == widget.initialDate.year && cellDate.month == widget.initialDate.month && cellDate.day == widget.initialDate.day;
            final isToday = cellDate.year == _today.year && cellDate.month == _today.month && cellDate.day == _today.day;

            return GestureDetector(
              onTap: () => widget.onDateSelected(cellDate),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isSelected ? AppColors.primaryGradient : null,
                  color: isSelected ? null : Colors.white.withValues(alpha: 0.18),
                  border: (!isSelected && isToday) ? Border.all(color: AppColors.primaryPink, width: 1.5) : null,
                ),
                child: Text(
                  '$dayNumber',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: (isSelected || isToday) ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : (isToday ? AppColors.primaryPink : AppColors.darkText),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// TASKS SCREEN
// ---------------------------------------------------------------------------
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  late final DateTime _today;
  late DateTime _selectedDate;
  late DateTime _visibleMonthDate;

  late final PageController _pageController;
  static const int _initialPage = 10000;
  late final DateTime _baseAnchorDate;

  final GlobalKey _monthSelectorKey = GlobalKey();
  final GlobalKey _reminderSelectorKey = GlobalKey();
  final GlobalKey _taskTimeSelectorKey = GlobalKey();

  TimeOfDay? _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  int _selectedBottomNavIndex = 0;

  CardViewState _cardViewState = CardViewState.list;
  TaskPriority _draftPriority = TaskPriority.high;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  TimeOfDay _draftTime = const TimeOfDay(hour: 9, minute: 0);
  bool _draftHasAlarm = true;

  TaskItem? _editingTask;
  int _selectedBucketCategoryIndex = 0;
  final List<String> _bucketCategories = [
    'Weekly Targets',
    'Monthly Targets',
    'Yearly Targets',
    'My Wishlist',
  ];
  final Map<int, TextEditingController> _bucketControllers = {
    0: TextEditingController(),
    1: TextEditingController(),
    2: TextEditingController(),
    3: TextEditingController(),
  };

  late List<TaskItem> _tasks;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _today = DateTime(now.year, now.month, now.day);
    _selectedDate = _today;
    _visibleMonthDate = _today;

    _baseAnchorDate = _today;
    _pageController = PageController(initialPage: _initialPage, viewportFraction: 0.125);
    _tasks = [];
  }

  @override
  void dispose() {
    _pageController.dispose();
    _titleController.dispose();
    _descController.dispose();
    for (final controller in _bucketControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  bool _hasTasksOnDate(DateTime date) => _tasks.any((task) => AppDateUtils.isSameDay(task.dueDate, date));

  DateTime _getDateForPage(int pageIndex) => _baseAnchorDate.add(Duration(days: pageIndex - _initialPage));

  int _getPageForDate(DateTime targetDate) => _initialPage + targetDate.difference(_baseAnchorDate).inDays;

  void _onDateTapped(DateTime date) {
    final targetPage = _getPageForDate(date);
    setState(() {
      _selectedDate = DateTime(date.year, date.month, date.day);
      _visibleMonthDate = _selectedDate;
    });

    if (_pageController.hasClients) {
      _pageController.animateToPage(targetPage, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  void _jumpToDate(DateTime targetDate) {
    final targetPage = _getPageForDate(targetDate);
    setState(() {
      _selectedDate = DateTime(targetDate.year, targetDate.month, targetDate.day);
      _visibleMonthDate = _selectedDate;
    });

    if (_pageController.hasClients) {
      _pageController.animateToPage(targetPage, duration: const Duration(milliseconds: 320), curve: Curves.easeInOut);
    }
  }

  TimeOfDay _parseTimeString(String timeStr) {
    try {
      final parts = timeStr.trim().split(' ');
      final hm = parts[0].split(':');
      int hour = int.parse(hm[0]);
      final minute = int.parse(hm[1]);
      if (parts.length > 1 && parts[1].toUpperCase() == 'PM' && hour != 12) {
        hour += 12;
      } else if (parts.length > 1 && parts[1].toUpperCase() == 'AM' && hour == 12) {
        hour = 0;
      }
      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return const TimeOfDay(hour: 9, minute: 0);
    }
  }

  void _openEditTask(TaskItem task) {
    setState(() {
      _editingTask = task;
      _draftPriority = task.priority;
      _titleController.text = task.title;
      _descController.text = task.subtitle;
      _draftTime = _parseTimeString(task.time);
      _draftHasAlarm = task.hasAlarm;
      _cardViewState = CardViewState.editTask;
    });
  }

  void _saveTaskAndReturn() {
    final title = _titleController.text.trim();
    final desc = _descController.text.trim();
    final formattedTime = AppDateUtils.formatTimeOfDay(_draftTime);

    if (title.isNotEmpty) {
      if (_editingTask != null) {
        setState(() {
          _editingTask!.title = title;
          _editingTask!.subtitle = desc.isEmpty ? 'Task note' : desc;
          _editingTask!.time = formattedTime;
          _editingTask!.priority = _draftPriority;
          _editingTask!.hasAlarm = _draftHasAlarm;
        });
      } else {
        final newTask = TaskItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: title,
          subtitle: desc.isEmpty ? 'Task note' : desc,
          time: formattedTime,
          priority: _draftPriority,
          hasAlarm: _draftHasAlarm,
          dueDate: _selectedDate,
        );
        setState(() => _tasks.insert(0, newTask));
      }
    }

    _titleController.clear();
    _descController.clear();
    _editingTask = null;
    FocusScope.of(context).unfocus();
    setState(() => _cardViewState = CardViewState.list);
  }

  void _postponeTaskToNextDay(TaskItem task) {
    setState(() => task.dueDate = task.dueDate.add(const Duration(days: 1)));
  }

  void _deleteTask(TaskItem task) {
    setState(() => _tasks.removeWhere((t) => t.id == task.id));
  }

  void _showTaskOptionsOverlay(BuildContext context, TaskItem task, GlobalKey key) {
    final renderBox = key.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;
    final screenHeight = MediaQuery.of(context).size.height;
    final fitsBelow = (offset.dy + size.height + 115) < screenHeight;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => entry.remove(), child: const SizedBox.expand()),
          ),
          Positioned(
            top: fitsBelow ? (offset.dy + size.height + 4) : (offset.dy - 110),
            right: MediaQuery.of(context).size.width - (offset.dx + size.width),
            child: Material(
              color: Colors.transparent,
              child: _TaskActionsOverlay(
                onPostpone: () {
                  entry.remove();
                  _postponeTaskToNextDay(task);
                },
                onDelete: () {
                  entry.remove();
                  _deleteTask(task);
                },
              ),
            ),
          ),
        ],
      ),
    );
    Overlay.of(context).insert(entry);
  }

  void _showMonthYearPicker() {
    final renderBox = _monthSelectorKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => entry.remove(), child: const SizedBox.expand()),
          ),
          Positioned(
            top: offset.dy + size.height + 8,
            left: offset.dx,
            child: Material(
              color: Colors.transparent,
              child: _MonthYearPickerOverlay(
                initialDate: _selectedDate,
                onDateSelected: (chosenDate) {
                  entry.remove();
                  _jumpToDate(chosenDate);
                },
              ),
            ),
          ),
        ],
      ),
    );
    Overlay.of(context).insert(entry);
  }

  void _showReminderPicker() {
    final renderBox = _reminderSelectorKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => entry.remove(), child: const SizedBox.expand()),
          ),
          Positioned(
            top: offset.dy + size.height + 8,
            right: 18,
            child: Material(
              color: Colors.transparent,
              child: _ReminderPickerOverlay(
                initialTime: _reminderTime,
                onTimeChanged: (newTime) => setState(() => _reminderTime = newTime),
              ),
            ),
          ),
        ],
      ),
    );
    Overlay.of(context).insert(entry);
  }

  void _showTaskTimePicker() {
    final renderBox = _taskTimeSelectorKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;
    final screenHeight = MediaQuery.of(context).size.height;
    final fitsBelow = (offset.dy + size.height + 175) < screenHeight;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => entry.remove(), child: const SizedBox.expand()),
          ),
          Positioned(
            top: fitsBelow ? (offset.dy + size.height + 8) : (offset.dy - 175),
            left: offset.dx,
            child: Material(
              color: Colors.transparent,
              child: _TimePickerOverlay(
                initialTime: _draftTime,
                onTimeChanged: (newTime) => setState(() => _draftTime = newTime),
              ),
            ),
          ),
        ],
      ),
    );
    Overlay.of(context).insert(entry);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AmbientGlowBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 8),
                    _buildCalendarCard(),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: GlassContainer(
                        borderRadius: BorderRadius.circular(26),
                        padding: const EdgeInsets.all(14),
                        blurX: 20,
                        blurY: 20,
                        opacity: 0.35,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(begin: const Offset(0.0, 0.04), end: Offset.zero).animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: _buildCurrentMiddleView(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _buildBottomNavWithFab(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentMiddleView() {
    switch (_cardViewState) {
      case CardViewState.list:
        return _buildTasksListView();
      case CardViewState.choosePriority:
        return _buildPrioritySelectionView();
      case CardViewState.editTask:
        return _buildTaskEditorView();
      case CardViewState.bucketList:
        return _buildBucketListView();
      case CardViewState.statistics:
        return _buildStatisticsView();
    }
  }

  Widget _buildTasksListView() {
    final currentDayTasks = _tasks.where((t) => AppDateUtils.isSameDay(t.dueDate, _selectedDate)).toList();
    final highTasks = currentDayTasks.where((t) => t.priority == TaskPriority.high && !t.isCompleted).toList();
    final medTasks = currentDayTasks.where((t) => t.priority == TaskPriority.medium && !t.isCompleted).toList();
    final lowTasks = currentDayTasks.where((t) => t.priority == TaskPriority.low && !t.isCompleted).toList();
    final completedTasks = currentDayTasks.where((t) => t.isCompleted).toList();

    return Column(
      key: const ValueKey('tasks_list_view'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (currentDayTasks.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text(
                'No tasks scheduled for this day ✨',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.subText),
              ),
            ),
          )
        else ...[
          if (highTasks.isNotEmpty) ...[
            _buildPrioritySection(title: 'High Priority', tasksCount: highTasks.length, flagColor: AppColors.highPriority, tasks: highTasks),
            const SizedBox(height: 14),
          ],
          if (medTasks.isNotEmpty) ...[
            _buildPrioritySection(title: 'Medium Priority', tasksCount: medTasks.length, flagColor: AppColors.medPriority, tasks: medTasks),
            const SizedBox(height: 14),
          ],
          if (lowTasks.isNotEmpty) ...[
            _buildPrioritySection(title: 'Low Priority', tasksCount: lowTasks.length, flagColor: AppColors.lowPriority, tasks: lowTasks),
            const SizedBox(height: 14),
          ],
          if (completedTasks.isNotEmpty) _buildCompletedSection(tasks: completedTasks),
        ],
      ],
    );
  }

  Widget _buildPrioritySelectionView() {
    return Column(
      key: const ValueKey('priority_selection_view'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: () => setState(() => _cardViewState = CardViewState.list),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.close_rounded, size: 18, color: AppColors.primaryPink),
              ),
            ),
            const Text('Select Priority', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.darkText)),
            const SizedBox(width: 30),
          ],
        ),
        const SizedBox(height: 16),
        _buildPrioritySelectTile(title: 'High Priority', subtitle: 'Urgent & Important tasks', color: AppColors.highPriority, priority: TaskPriority.high),
        const SizedBox(height: 10),
        _buildPrioritySelectTile(title: 'Medium Priority', subtitle: 'Standard daily essential tasks', color: AppColors.medPriority, priority: TaskPriority.medium),
        const SizedBox(height: 10),
        _buildPrioritySelectTile(title: 'Low Priority', subtitle: 'Flexible tasks to do when free', color: AppColors.lowPriority, priority: TaskPriority.low),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildPrioritySelectTile({
    required String title,
    required String subtitle,
    required Color color,
    required TaskPriority priority,
  }) {
    return InkWell(
      onTap: () {
        setState(() {
          _editingTask = null;
          _draftPriority = priority;
          _titleController.clear();
          _descController.clear();
          _draftTime = const TimeOfDay(hour: 9, minute: 0);
          _draftHasAlarm = true;
          _cardViewState = CardViewState.editTask;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(Icons.flag_rounded, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.darkText)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.subText)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.subText, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskEditorView() {
    Color activeColor;
    String priorityText;
    switch (_draftPriority) {
      case TaskPriority.high:
        activeColor = AppColors.highPriority;
        priorityText = 'High Priority';
        break;
      case TaskPriority.medium:
        activeColor = AppColors.medPriority;
        priorityText = 'Medium Priority';
        break;
      case TaskPriority.low:
        activeColor = AppColors.lowPriority;
        priorityText = 'Low Priority';
        break;
    }

    return Column(
      key: const ValueKey('task_editor_view'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: _saveTaskAndReturn,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_back_rounded, size: 16, color: AppColors.primaryPink),
                    SizedBox(width: 4),
                    Text('Back', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryPink)),
                  ],
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                setState(() {
                  if (_draftPriority == TaskPriority.high) {
                    _draftPriority = TaskPriority.medium;
                  } else if (_draftPriority == TaskPriority.medium) {
                    _draftPriority = TaskPriority.low;
                  } else {
                    _draftPriority = TaskPriority.high;
                  }
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: activeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: activeColor.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.flag_rounded, size: 13, color: activeColor),
                    const SizedBox(width: 4),
                    Text(priorityText, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: activeColor)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
          ),
          child: TextField(
            controller: _titleController,
            autofocus: false,
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: AppColors.darkText),
            decoration: const InputDecoration(
              hintText: 'Task Title...',
              hintStyle: TextStyle(color: AppColors.subText, fontSize: 14, fontWeight: FontWeight.w500),
              border: InputBorder.none,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.notes_rounded, size: 14, color: activeColor),
                  const SizedBox(width: 6),
                  const Text('Notes / Description', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.subText)),
                ],
              ),
              const SizedBox(height: 4),
              TextField(
                controller: _descController,
                autofocus: false,
                maxLines: 3,
                minLines: 2,
                style: const TextStyle(fontSize: 13, color: AppColors.darkText, height: 1.4),
                decoration: const InputDecoration(
                  hintText: 'Add details, sub-notes, or checklist...',
                  hintStyle: TextStyle(color: Color(0xFFB5A6AB), fontSize: 12),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            GestureDetector(
              key: _taskTimeSelectorKey,
              onTap: _showTaskTimePicker,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.access_time_rounded, size: 16, color: activeColor),
                    const SizedBox(width: 6),
                    Text(
                      'Time: ${AppDateUtils.formatTimeOfDay(_draftTime)}',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: activeColor),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.subText),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () => setState(() => _draftHasAlarm = !_draftHasAlarm),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _draftHasAlarm ? AppColors.primaryPink.withValues(alpha: 0.12) : Colors.white.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _draftHasAlarm ? AppColors.primaryPink.withValues(alpha: 0.6) : Colors.white.withValues(alpha: 0.85),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _draftHasAlarm ? Icons.notifications_active_rounded : Icons.notifications_off_rounded,
                      size: 16,
                      color: _draftHasAlarm ? AppColors.primaryPink : AppColors.subText,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _draftHasAlarm ? 'Reminder On' : 'Reminder Off',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _draftHasAlarm ? AppColors.primaryPink : AppColors.subText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          '* Tapping Back or ✓ will auto-save task.',
          style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: AppColors.subText),
        ),
      ],
    );
  }

  Widget _buildBucketListView() {
    return Column(
      key: const ValueKey('bucket_list_view'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: () {
                FocusScope.of(context).unfocus();
                setState(() {
                  _cardViewState = CardViewState.list;
                  _selectedBottomNavIndex = 0;
                });
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.85)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_back_rounded, size: 16, color: AppColors.primaryPink),
                    SizedBox(width: 4),
                    Text('Back', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryPink)),
                  ],
                ),
              ),
            ),
            const Text('Bucket List', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.darkText)),
            const SizedBox(width: 50),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _bucketCategories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final isSelected = _selectedBucketCategoryIndex == index;
              return GestureDetector(
                onTap: () => setState(() => _selectedBucketCategoryIndex = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: isSelected ? AppColors.primaryGradient : null,
                    color: isSelected ? null : Colors.white.withValues(alpha: 0.4),
                    border: Border.all(color: isSelected ? Colors.transparent : Colors.white.withValues(alpha: 0.8), width: 1.1),
                    boxShadow: isSelected
                        ? [BoxShadow(color: AppColors.primaryPink.withValues(alpha: 0.28), blurRadius: 6, offset: const Offset(0, 2))]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      _bucketCategories[index],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        color: isSelected ? Colors.white : AppColors.darkText,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: Container(
            constraints: const BoxConstraints(minHeight: 140),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.52),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(Icons.edit_note_rounded, size: 18, color: AppColors.primaryPink),
                    const SizedBox(width: 6),
                    Text(
                      '${_bucketCategories[_selectedBucketCategoryIndex]} Notes',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.subText),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _bucketControllers[_selectedBucketCategoryIndex],
                  keyboardType: TextInputType.multiline,
                  maxLines: null,
                  minLines: 5,
                  scrollPhysics: const NeverScrollableScrollPhysics(),
                  style: const TextStyle(fontSize: 13.5, color: AppColors.darkText, height: 1.45),
                  decoration: InputDecoration(
                    hintText: 'Write down your ${_bucketCategories[_selectedBucketCategoryIndex].toLowerCase()} here...',
                    hintStyle: const TextStyle(color: Color(0xFFB5A6AB), fontSize: 12.5),
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Row(
          children: [
            Icon(Icons.check_circle_outline_rounded, size: 12, color: AppColors.subText),
            SizedBox(width: 4),
            Text('Changes auto-save automatically.', style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: AppColors.subText)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatisticsView() {
    return Column(
      key: const ValueKey('statistics_view'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: () {
                setState(() {
                  _cardViewState = CardViewState.list;
                  _selectedBottomNavIndex = 0;
                });
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.85)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_back_rounded, size: 16, color: AppColors.primaryPink),
                    SizedBox(width: 4),
                    Text('Back', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryPink)),
                  ],
                ),
              ),
            ),
            const Text('Statistics', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.darkText)),
            const SizedBox(width: 50),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 180),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.52),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.2),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.insert_chart_outlined_rounded, size: 38, color: AppColors.primaryPink),
              SizedBox(height: 8),
              Text('Task Analytics & Overview', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.darkText)),
              SizedBox(height: 4),
              Text('Your statistics and analytics details will appear here.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppColors.subText)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    final hasReminder = _reminderTime != null;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const AppBackButton(),
        Column(
          children: [
            const Text(
              'My Tasks',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 0.2, color: AppColors.darkText),
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  hasReminder ? Icons.notifications_active_rounded : Icons.notifications_off_rounded,
                  size: 13,
                  color: AppColors.primaryPink.withValues(alpha: 0.9),
                ),
                const SizedBox(width: 4),
                Text(
                  hasReminder ? 'Reminder: ${AppDateUtils.formatTimeOfDay(_reminderTime!)}' : 'Reminder: Off',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryPink.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ],
        ),
        InkWell(
          key: _reminderSelectorKey,
          onTap: _showReminderPicker,
          borderRadius: BorderRadius.circular(14),
          child: GlassContainer(
            width: 56,
            height: 44,
            borderRadius: BorderRadius.circular(14),
            blurX: 14,
            blurY: 14,
            opacity: 0.32,
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.alarm, size: 18, color: AppColors.primaryPink),
                const SizedBox(height: 1),
                Text(
                  hasReminder ? 'Reminder' : 'Off',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 8.5, color: AppColors.subText, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCalendarCard() {
    final monthName = AppDateUtils.fullMonths[_visibleMonthDate.month - 1];
    final year = _visibleMonthDate.year;

    return GlassContainer(
      borderRadius: BorderRadius.circular(22),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      blurX: 20,
      blurY: 20,
      opacity: 0.35,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: InkWell(
              key: _monthSelectorKey,
              borderRadius: BorderRadius.circular(16),
              onTap: _showMonthYearPicker,
              child: GlassContainer(
                borderRadius: BorderRadius.circular(16),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                opacity: 0.40,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$monthName $year', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.darkText)),
                    const SizedBox(width: 4),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.subText),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(maxWidth: 20),
                icon: const Icon(Icons.chevron_left_rounded, color: AppColors.subText, size: 22),
                onPressed: () => _pageController.previousPage(duration: const Duration(milliseconds: 280), curve: Curves.easeInOut),
              ),
              Expanded(
                child: SizedBox(
                  height: 64,
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (pageIndex) => setState(() => _visibleMonthDate = _getDateForPage(pageIndex)),
                    itemBuilder: (context, pageIndex) {
                      final date = _getDateForPage(pageIndex);
                      final isSelected = AppDateUtils.isSameDay(date, _selectedDate);
                      final isToday = AppDateUtils.isSameDay(date, _today);
                      final hasTasks = _hasTasksOnDate(date);

                      return Center(
                        child: GestureDetector(
                          onTap: () => _onDateTapped(date),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 38,
                            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                            decoration: BoxDecoration(
                              gradient: isSelected ? AppColors.primaryGradient : null,
                              color: isSelected ? null : Colors.transparent,
                              borderRadius: BorderRadius.circular(13),
                              border: (isToday && !isSelected) ? Border.all(color: AppColors.primaryPink, width: 1.5) : null,
                              boxShadow: isSelected
                                  ? [BoxShadow(color: AppColors.primaryPink.withValues(alpha: 0.35), blurRadius: 7, offset: const Offset(0, 3))]
                                  : null,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  AppDateUtils.shortWeekdays[date.weekday - 1],
                                  style: TextStyle(
                                    fontSize: 9.0,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected ? Colors.white70 : (isToday ? AppColors.primaryPink : AppColors.subText),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${date.day}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white : (isToday ? AppColors.primaryPink : AppColors.darkText),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: hasTasks ? (isSelected ? Colors.white : const Color(0xFFFF8DA1)) : Colors.transparent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(maxWidth: 20),
                icon: const Icon(Icons.chevron_right_rounded, color: AppColors.subText, size: 22),
                onPressed: () => _pageController.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeInOut),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPrioritySection({
    required String title,
    required int tasksCount,
    required Color flagColor,
    required List<TaskItem> tasks,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.flag_rounded, color: flagColor, size: 18),
            const SizedBox(width: 6),
            Text(title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.darkText)),
            const SizedBox(width: 6),
            Text('$tasksCount Tasks', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: flagColor)),
          ],
        ),
        const SizedBox(height: 8),
        ...tasks.map((task) => _buildTaskCard(task, accentColor: flagColor)),
      ],
    );
  }

  Widget _buildCompletedSection({required List<TaskItem> tasks}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 17,
              height: 17,
              decoration: const BoxDecoration(color: Color(0xFFBDBDBD), shape: BoxShape.circle),
              child: const Icon(Icons.check, size: 12, color: Colors.white),
            ),
            const SizedBox(width: 6),
            const Text('Completed', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.darkText)),
            const SizedBox(width: 6),
            Text(
              '${tasks.length} ${tasks.length == 1 ? "Task" : "Tasks"}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF9E9E9E)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...tasks.map((task) => _buildTaskCard(task, isDone: true, accentColor: const Color(0xFFC7B1B7))),
      ],
    );
  }

  Widget _buildTaskCard(TaskItem task, {bool isDone = false, required Color accentColor}) {
    final GlobalKey actionKey = GlobalKey();

    return InkWell(
      onTap: () => _openEditTask(task),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD67389).withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(
                  width: 4.5,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 12, right: 8),
                child: Row(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => task.isCompleted = !task.isCompleted),
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isDone ? const Color(0xFFFF7E98) : Colors.transparent,
                            border: Border.all(
                              color: isDone ? const Color(0xFFFF7E98) : accentColor.withValues(alpha: 0.8),
                              width: 1.5,
                            ),
                          ),
                          child: isDone ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isDone ? AppColors.subText : AppColors.darkText,
                              decoration: isDone ? TextDecoration.lineThrough : null,
                              decorationColor: AppColors.subText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(Icons.notes_rounded, size: 11, color: AppColors.subText.withValues(alpha: 0.8)),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  task.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 10.5, color: AppColors.subText.withValues(alpha: 0.9)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.access_time_rounded, size: 12, color: accentColor),
                          const SizedBox(width: 4),
                          Text(task.time, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: accentColor)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      task.hasAlarm ? Icons.notifications_none_rounded : Icons.notifications_off_outlined,
                      size: 17,
                      color: task.hasAlarm ? AppColors.primaryPink.withValues(alpha: 0.85) : AppColors.subText.withValues(alpha: 0.5),
                    ),
                    GestureDetector(
                      key: actionKey,
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _showTaskOptionsOverlay(context, task, actionKey),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                        child: Icon(Icons.more_vert_rounded, size: 18, color: AppColors.subText),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavWithFab() {
    final isEditing = _cardViewState != CardViewState.list;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      child: Stack(
        alignment: Alignment.centerRight,
        clipBehavior: Clip.none,
        children: [
          GlassContainer(
            height: 56,
            borderRadius: BorderRadius.circular(28),
            opacity: 0.40,
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() {
                      _selectedBottomNavIndex = 0;
                      _cardViewState = CardViewState.statistics;
                    }),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.bar_chart_rounded, size: 22, color: _selectedBottomNavIndex == 0 ? AppColors.primaryPink : AppColors.subText),
                        const SizedBox(height: 2),
                        Text(
                          'Statistics',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _selectedBottomNavIndex == 0 ? AppColors.primaryPink : AppColors.subText),
                        ),
                        const SizedBox(height: 2),
                        if (_selectedBottomNavIndex == 0)
                          Container(width: 38, height: 2, decoration: BoxDecoration(color: AppColors.primaryPink, borderRadius: BorderRadius.circular(2))),
                      ],
                    ),
                  ),
                ),
                Container(width: 1, height: 24, color: Colors.white.withValues(alpha: 0.6)),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() {
                      _selectedBottomNavIndex = 1;
                      _cardViewState = CardViewState.bucketList;
                    }),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today_outlined, size: 19, color: _selectedBottomNavIndex == 1 ? AppColors.primaryPink : AppColors.subText),
                        const SizedBox(height: 2),
                        Text(
                          'Bucket List',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _selectedBottomNavIndex == 1 ? AppColors.primaryPink : AppColors.subText),
                        ),
                        const SizedBox(height: 2),
                        if (_selectedBottomNavIndex == 1)
                          Container(width: 38, height: 2, decoration: BoxDecoration(color: AppColors.primaryPink, borderRadius: BorderRadius.circular(2))),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Positioned(
            right: 8,
            child: GestureDetector(
              onTap: () {
                if (_cardViewState == CardViewState.list) {
                  setState(() => _cardViewState = CardViewState.choosePriority);
                } else if (_cardViewState == CardViewState.editTask) {
                  _saveTaskAndReturn();
                } else {
                  setState(() {
                    _cardViewState = CardViewState.list;
                    _selectedBottomNavIndex = 0;
                  });
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                  boxShadow: [
                    BoxShadow(color: AppColors.primaryPink.withValues(alpha: 0.4), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Icon(isEditing ? Icons.check_rounded : Icons.add, color: Colors.white, size: 26),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskActionsOverlay extends StatelessWidget {
  final VoidCallback onPostpone;
  final VoidCallback onDelete;

  const _TaskActionsOverlay({required this.onPostpone, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      width: 195,
      borderRadius: BorderRadius.circular(18),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      blurX: 20,
      blurY: 20,
      opacity: 0.45,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onPostpone,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(color: AppColors.primaryPink.withValues(alpha: 0.12), shape: BoxShape.circle),
                    child: const Icon(Icons.event_repeat_rounded, size: 16, color: AppColors.primaryPink),
                  ),
                  const SizedBox(width: 9),
                  const Expanded(
                    child: Text('Postpone to tomorrow', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.darkText)),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 4, thickness: 0.8, color: Colors.white.withValues(alpha: 0.6)),
          InkWell(
            onTap: onDelete,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(color: Colors.redAccent.withValues(alpha: 0.12), shape: BoxShape.circle),
                    child: const Icon(Icons.delete_outline_rounded, size: 16, color: Colors.redAccent),
                  ),
                  const SizedBox(width: 9),
                  const Expanded(
                    child: Text('Delete Task', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.redAccent)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimePickerOverlay extends StatefulWidget {
  final TimeOfDay initialTime;
  final ValueChanged<TimeOfDay> onTimeChanged;

  const _TimePickerOverlay({required this.initialTime, required this.onTimeChanged});

  @override
  State<_TimePickerOverlay> createState() => _TimePickerOverlayState();
}

class _TimePickerOverlayState extends State<_TimePickerOverlay> {
  late int _selectedHour;
  late int _selectedMinute;
  late bool _isAm;

  late final FixedExtentScrollController _hourScrollController;
  late final FixedExtentScrollController _minScrollController;

  @override
  void initState() {
    super.initState();
    _selectedHour = widget.initialTime.hourOfPeriod == 0 ? 12 : widget.initialTime.hourOfPeriod;
    _selectedMinute = widget.initialTime.minute;
    _isAm = widget.initialTime.period == DayPeriod.am;

    _hourScrollController = FixedExtentScrollController(initialItem: (_selectedHour - 1) + 1200);
    _minScrollController = FixedExtentScrollController(initialItem: _selectedMinute + 6000);
  }

  @override
  void dispose() {
    _hourScrollController.dispose();
    _minScrollController.dispose();
    super.dispose();
  }

  void _notifyChange() {
    int hr = _selectedHour;
    if (_isAm) {
      if (hr == 12) hr = 0;
    } else {
      if (hr != 12) hr += 12;
    }
    widget.onTimeChanged(TimeOfDay(hour: hr, minute: _selectedMinute));
  }

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      width: 220,
      borderRadius: BorderRadius.circular(22),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      blurX: 20,
      blurY: 20,
      opacity: 0.45,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            children: [
              Icon(Icons.access_time_rounded, size: 15, color: AppColors.primaryPink),
              SizedBox(width: 6),
              Text('Select Time', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.darkText)),
            ],
          ),
          const SizedBox(height: 10),
          AppTimeWheelPicker(
            hourController: _hourScrollController,
            minController: _minScrollController,
            selectedHour: _selectedHour,
            selectedMinute: _selectedMinute,
            isAm: _isAm,
            onHourChanged: (index) {
              setState(() => _selectedHour = index + 1);
              _notifyChange();
            },
            onMinuteChanged: (index) {
              setState(() => _selectedMinute = index);
              _notifyChange();
            },
            onToggleAmPm: () {
              setState(() => _isAm = !_isAm);
              _notifyChange();
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SEARCH SCREEN
// ---------------------------------------------------------------------------
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedFilterIndex = 0;
  bool _isSearching = false;

  final List<Map<String, dynamic>> _filters = [
    {'label': 'All', 'icon': Icons.check_box_outlined, 'type': null},
    {'label': 'Tasks', 'icon': Icons.flag_outlined, 'type': ItemType.task},
    {'label': 'Notes', 'icon': Icons.article_outlined, 'type': ItemType.note},
    {'label': 'Journals', 'icon': Icons.menu_book_rounded, 'type': ItemType.journal},
  ];

  final List<String> _recentSearches = [
    'workout',
    'reading',
    'goals',
    'may 2025',
    'physics notes',
  ];

  final List<SearchableRecord> _allItems = [
    SearchableRecord(id: '1', title: 'Workout & Fitness Routine', subtitle: 'Leg day & core workout exercises', type: ItemType.task, date: 'Today'),
    SearchableRecord(id: '2', title: 'Physics – Electromagnetism', subtitle: 'Electric current is the flow of charge', type: ItemType.note, date: '3 Apr'),
    SearchableRecord(id: '3', title: 'Daily Goals & Intentions', subtitle: 'Complete flutter glassmorphic UI updates', type: ItemType.task, date: 'Yesterday'),
    SearchableRecord(id: '4', title: 'Reading Atomic Habits', subtitle: 'Key insights from Chapter 4 on habit loops', type: ItemType.journal, date: '28 Mar'),
    SearchableRecord(id: '5', title: 'Trip to Manali (May 2025)', subtitle: 'Travel gear packing list and stays', type: ItemType.journal, date: '15 May'),
    SearchableRecord(id: '6', title: 'Weekly Reflections', subtitle: 'Progress report and personal reflections', type: ItemType.journal, date: '20 Mar'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _triggerSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      setState(() {
        _isSearching = true;
        if (!_recentSearches.contains(query.toLowerCase())) {
          _recentSearches.insert(0, query.toLowerCase());
        }
      });
      FocusScope.of(context).unfocus();
    }
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _isSearching = false;
    });
  }

  void _removeRecentSearch(int index) {
    setState(() => _recentSearches.removeAt(index));
  }

  List<SearchableRecord> get _filteredResults {
    final query = _searchController.text.trim().toLowerCase();
    final currentFilterType = _filters[_selectedFilterIndex]['type'] as ItemType?;

    return _allItems.where((item) {
      final matchesQuery = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.subtitle.toLowerCase().contains(query);

      final matchesFilter = currentFilterType == null || item.type == currentFilterType;
      return matchesQuery && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final hasText = _searchController.text.trim().isNotEmpty;

    return Scaffold(
      body: AmbientGlowBackground(
        child: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 236, 20, 40),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  child: _isSearching
                      ? _buildResultsSection(key: const ValueKey('results_card'))
                      : _buildRecentSearchesSection(key: const ValueKey('recent_card')),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _buildPinnedGlassHeader(hasText: hasText),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPinnedGlassHeader({required bool hasText}) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchBar(hasText: hasText),
                const SizedBox(height: 16),
                const Text('Quick Filters', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.darkText)),
                const SizedBox(height: 10),
                _buildFilterChips(),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: AppBackButton(
              onTap: () {
                if (_isSearching) {
                  _clearSearch();
                } else if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
            ),
          ),
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Search',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.darkText, letterSpacing: -0.3),
              ),
              SizedBox(height: 3),
              Text('Find your tasks, notes and more...', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.subText)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar({required bool hasText}) {
    return GlassContainer(
      borderRadius: BorderRadius.circular(28),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      blurX: 20,
      blurY: 20,
      opacity: 0.35,
      child: Row(
        children: [
          GestureDetector(
            onTap: hasText ? _triggerSearch : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: hasText ? AppColors.primaryGradient : null,
                boxShadow: hasText
                    ? [BoxShadow(color: AppColors.primaryPink.withValues(alpha: 0.4), blurRadius: 8, offset: const Offset(0, 3))]
                    : [],
              ),
              child: Icon(Icons.search_rounded, color: hasText ? Colors.white : AppColors.lightIconPink, size: 22),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {
                  if (val.trim().isEmpty) _isSearching = false;
                });
              },
              onSubmitted: (_) => _triggerSearch(),
              style: const TextStyle(fontSize: 14.5, color: AppColors.darkText, fontWeight: FontWeight.w500),
              decoration: const InputDecoration(
                hintText: 'Search tasks, notes, journals...',
                hintStyle: TextStyle(color: Color(0xFF9E8E94), fontSize: 14.5, fontWeight: FontWeight.w400),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          GestureDetector(
            onTap: hasText ? _clearSearch : null,
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryPink.withValues(alpha: hasText ? 0.12 : 0.08),
              ),
              child: const Icon(Icons.close_rounded, size: 16, color: AppColors.primaryPink),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: List.generate(_filters.length, (index) {
          final filter = _filters[index];
          final isSelected = _selectedFilterIndex == index;

          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: GestureDetector(
              onTap: () => setState(() => _selectedFilterIndex = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                child: isSelected
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: AppColors.primaryGradient,
                          boxShadow: [
                            BoxShadow(color: AppColors.primaryPink.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(filter['icon'] as IconData, color: Colors.white, size: 18),
                            const SizedBox(width: 7),
                            Text(filter['label'] as String, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      )
                    : GlassContainer(
                        borderRadius: BorderRadius.circular(20),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                        blurX: 16,
                        blurY: 16,
                        opacity: 0.32,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(filter['icon'] as IconData, color: AppColors.primaryPink, size: 18),
                            const SizedBox(width: 7),
                            Text(filter['label'] as String, style: const TextStyle(color: AppColors.darkText, fontSize: 13.5, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildRecentSearchesSection({Key? key}) {
    return GlassContainer(
      key: key,
      borderRadius: BorderRadius.circular(28),
      padding: const EdgeInsets.all(18),
      blurX: 22,
      blurY: 22,
      opacity: 0.32,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.history_rounded, color: AppColors.primaryPink, size: 22),
              SizedBox(width: 10),
              Text('Recent Searches', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: AppColors.darkText)),
            ],
          ),
          const SizedBox(height: 14),
          if (_recentSearches.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('No recent searches', style: TextStyle(fontSize: 13, color: AppColors.subText, fontWeight: FontWeight.w500)),
              ),
            )
          else
            Column(
              children: List.generate(
                _recentSearches.length,
                (index) => Padding(
                  padding: EdgeInsets.only(bottom: index == _recentSearches.length - 1 ? 0 : 10),
                  child: _buildRecentSearchTile(
                    title: _recentSearches[index],
                    onDelete: () => _removeRecentSearch(index),
                    onTap: () {
                      _searchController.text = _recentSearches[index];
                      _triggerSearch();
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResultsSection({Key? key}) {
    final results = _filteredResults;
    final filterLabel = _filters[_selectedFilterIndex]['label'] as String;

    return GlassContainer(
      key: key,
      borderRadius: BorderRadius.circular(28),
      padding: const EdgeInsets.all(18),
      blurX: 22,
      blurY: 22,
      opacity: 0.32,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: AppColors.primaryPink, size: 20),
              const SizedBox(width: 10),
              Text('Results in $filterLabel', style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: AppColors.darkText)),
              const Spacer(),
              Text('${results.length} found', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.subText)),
            ],
          ),
          const SizedBox(height: 14),
          if (results.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.search_off_rounded, size: 40, color: AppColors.primaryPink.withValues(alpha: 0.4)),
                    const SizedBox(height: 10),
                    const Text('No matching results found', style: TextStyle(fontSize: 14, color: AppColors.subText, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            )
          else
            Column(
              children: List.generate(
                results.length,
                (index) => Padding(
                  padding: EdgeInsets.only(bottom: index == results.length - 1 ? 0 : 10),
                  child: _buildResultTile(results[index]),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResultTile(SearchableRecord item) {
    IconData typeIcon;
    switch (item.type) {
      case ItemType.task:
        typeIcon = Icons.check_circle_outline_rounded;
        break;
      case ItemType.note:
        typeIcon = Icons.description_outlined;
        break;
      case ItemType.journal:
        typeIcon = Icons.menu_book_rounded;
        break;
    }

    return GlassContainer(
      borderRadius: BorderRadius.circular(20),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      blurX: 14,
      blurY: 14,
      opacity: 0.22,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: AppColors.primaryGradient),
            child: Icon(typeIcon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: const TextStyle(fontSize: 14.5, color: AppColors.darkText, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(item.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.subText, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(item.date, style: const TextStyle(fontSize: 11, color: AppColors.mutedText, fontWeight: FontWeight.w600)),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, color: AppColors.mutedText, size: 20),
        ],
      ),
    );
  }

  Widget _buildRecentSearchTile({
    required String title,
    required VoidCallback onDelete,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: GlassContainer(
        borderRadius: BorderRadius.circular(20),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        blurX: 14,
        blurY: 14,
        opacity: 0.22,
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: AppColors.lightIconPink, size: 21),
            const SizedBox(width: 14),
            Expanded(
              child: Text(title, style: const TextStyle(fontSize: 14.5, color: AppColors.darkText, fontWeight: FontWeight.w600)),
            ),
            GestureDetector(
              onTap: onDelete,
              child: const Padding(
                padding: EdgeInsets.all(4.0),
                child: Icon(Icons.close_rounded, color: AppColors.lightIconPink, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
