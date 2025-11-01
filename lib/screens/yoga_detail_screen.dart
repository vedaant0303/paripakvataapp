import 'package:flutter/material.dart';
import '../widgets/custom_app_bar.dart';

class YogaDetailScreen extends StatelessWidget {
  final YogaPose pose;

  const YogaDetailScreen({super.key, required this.pose});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF3F0),
      appBar: const CustomAppBar(showBackButton: true),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Image
            _buildHeroImage(),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Description
                  _buildTitleSection(),

                  const SizedBox(height: 24),

                  // Benefits
                  _buildBenefitsSection(),

                  const SizedBox(height: 24),

                  // Instructions
                  _buildInstructionsSection(),

                  const SizedBox(height: 24),

                  // Safety Notes
                  _buildSafetySection(),

                  const SizedBox(height: 24),

                  // Duration/Repetitions
                  _buildDurationSection(),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroImage() {
    return Container(
      height: 280,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFE1BEE7),
            const Color(0xFFBA68C8).withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: pose.imagePath != null
          ? pose.imagePath!.startsWith('http')
              ? Image.network(
                  pose.imagePath!,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                        color: Colors.white,
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Icon(
                        Icons.self_improvement,
                        size: 120,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    );
                  },
                )
              : Image.asset(
                  pose.imagePath!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Icon(
                        Icons.self_improvement,
                        size: 120,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    );
                  },
                )
          : Center(
              child: Icon(
                Icons.self_improvement,
                size: 120,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
    );
  }

  Widget _buildTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          pose.name,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFFBA68C8),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          pose.description,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey.shade700,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildBenefitsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF81C784), Color(0xFF66BB6A)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.favorite,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Benefits',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF81C784),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...pose.benefits.asMap().entries.map((entry) {
            final isLast = entry.key == pose.benefits.length - 1;
            final benefit = entry.value;
            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Color(0xFF81C784),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      benefit,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade800,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildInstructionsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF64B5F6), Color(0xFF42A5F5)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.list_alt,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Instructions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF64B5F6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...pose.instructions.asMap().entries.map((entry) {
            final index = entry.key;
            final instruction = entry.value;
            final isLast = index == pose.instructions.length - 1;
            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF64B5F6), Color(0xFF42A5F5)],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      instruction,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade800,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSafetySection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9C4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFFFC107).withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFC107).withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFC107),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Safety Notes',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFF57C00),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...pose.safetyNotes.asMap().entries.map((entry) {
            final isLast = entry.key == pose.safetyNotes.length - 1;
            final note = entry.value;
            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF57C00),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      note,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Color(0xFF5D4037),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDurationSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFB6C1), Color(0xFFFF69B4)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF69B4).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildDurationItem(
            Icons.timer,
            'Duration',
            pose.duration,
          ),
          Container(
            width: 1,
            height: 40,
            color: Colors.white.withOpacity(0.5),
          ),
          _buildDurationItem(
            Icons.repeat,
            'Repetitions',
            pose.repetitions,
          ),
        ],
      ),
    );
  }

  Widget _buildDurationItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 32),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.9),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// Yoga Pose Model
class YogaPose {
  final String name;
  final String description;
  final List<String> instructions;
  final List<String> benefits;
  final List<String> safetyNotes;
  final String duration;
  final String repetitions;
  final String? imagePath;

  YogaPose({
    required this.name,
    required this.description,
    required this.instructions,
    required this.benefits,
    required this.safetyNotes,
    required this.duration,
    required this.repetitions,
    this.imagePath,
  });
}

// Sample yoga poses data
class YogaPosesData {
  static final List<YogaPose> poses = [
    YogaPose(
      name: 'Cat-Cow Stretch',
      description:
          'Gentle spinal movement to relieve back tension and improve flexibility',
      instructions: [
        'Start on hands and knees in tabletop position',
        'Inhale, drop belly, lift head and tailbone (Cow pose)',
        'Exhale, round spine, tuck chin to chest (Cat pose)',
        'Repeat 5-10 times slowly',
      ],
      benefits: [
        'Relieves back and neck tension',
        'Improves spinal flexibility',
        'Massages internal organs',
        'Reduces stress and calms the mind',
      ],
      safetyNotes: [
        'Avoid if experiencing severe back pain',
        'Move gently, don\'t force the stretch',
        'Keep wrists aligned under shoulders',
      ],
      duration: '2-3 min',
      repetitions: '5-10 times',
      imagePath: 'assets/yoga/cat_cow.jpg',
    ),
    YogaPose(
      name: 'Child\'s Pose',
      description:
          'Resting pose that gently stretches the hips, thighs, and ankles',
      instructions: [
        'Kneel on the floor, touch big toes together',
        'Sit back on heels, separate knees hip-width',
        'Exhale and lay torso down between thighs',
        'Extend arms forward or rest alongside body',
        'Hold for 30 seconds to several minutes',
      ],
      benefits: [
        'Relieves stress and fatigue',
        'Stretches hips, thighs, and ankles',
        'Calms the brain and nervous system',
        'Reduces back and neck pain',
      ],
      safetyNotes: [
        'Avoid if you have knee injuries',
        'Place a cushion under hips if uncomfortable',
        'Use blanket under forehead for support',
      ],
      duration: '1-5 min',
      repetitions: 'Hold',
      imagePath: 'assets/yoga/childs_pose.jpg',
    ),
    YogaPose(
      name: 'Butterfly Stretch',
      description: 'Hip-opening pose that improves flexibility and circulation',
      instructions: [
        'Sit with spine straight, bend knees outward',
        'Bring soles of feet together in front',
        'Hold feet with hands, gently press knees down',
        'Keep spine long, breathe deeply',
        'Gently flutter knees like butterfly wings',
      ],
      benefits: [
        'Opens hips and inner thighs',
        'Improves circulation in pelvic area',
        'Reduces fatigue and anxiety',
        'Stimulates abdominal organs',
      ],
      safetyNotes: [
        'Don\'t force knees down',
        'Keep spine straight, don\'t round back',
        'Stop if you feel sharp pain',
      ],
      duration: '2-5 min',
      repetitions: 'Hold or flutter',
      imagePath: 'assets/yoga/butterfly.webp',
    ),
    YogaPose(
      name: 'Gentle Squats',
      description:
          'Strengthening pose that prepares the body and improves lower body strength',
      instructions: [
        'Stand with feet hip-width apart',
        'Point toes slightly outward',
        'Slowly lower hips, keeping heels down',
        'Keep spine straight, chest lifted',
        'Hold for a few breaths, rise slowly',
      ],
      benefits: [
        'Strengthens legs and pelvic floor',
        'Improves balance and stability',
        'Opens hips and lower back',
        'Prepares body for physical activity',
      ],
      safetyNotes: [
        'Keep knees aligned with toes',
        'Don\'t squat too deep if uncomfortable',
        'Hold onto support if needed for balance',
        'Stop if experiencing pelvic pressure',
      ],
      duration: '30 sec',
      repetitions: '5-10 times',
      imagePath:
          'https://images.unsplash.com/photo-1518611012118-696072aa579a?w=800&q=80',
    ),
    YogaPose(
      name: 'Seated Forward Bend',
      description:
          'Calming pose that stretches the spine, shoulders, and hamstrings',
      instructions: [
        'Sit with legs extended straight in front',
        'Inhale and lengthen your spine upward',
        'Exhale and slowly fold forward from hips',
        'Reach for feet, ankles, or shins',
        'Hold for 30 seconds to 3 minutes',
      ],
      benefits: [
        'Calms the brain and relieves stress',
        'Stretches spine, shoulders, and hamstrings',
        'Improves digestion',
        'Reduces anxiety and fatigue',
      ],
      safetyNotes: [
        'Bend from hips, not from waist',
        'Keep knees slightly bent if needed',
        'Don\'t force the stretch',
        'Use a strap around feet if needed',
      ],
      duration: '1-3 min',
      repetitions: 'Hold',
      imagePath: 'assets/yoga/forward_bend.jpg',
    ),
    YogaPose(
      name: 'Legs-Up-the-Wall',
      description:
          'Restorative inversion that reduces swelling and promotes relaxation',
      instructions: [
        'Sit sideways against a wall',
        'Swing legs up the wall as you lie back',
        'Rest arms at sides, palms facing up',
        'Close eyes and breathe deeply',
        'Stay for 5-15 minutes',
      ],
      benefits: [
        'Reduces leg swelling and fatigue',
        'Improves circulation',
        'Relieves lower back tension',
        'Calms the nervous system',
      ],
      safetyNotes: [
        'Avoid in late pregnancy',
        'Place blanket under hips for support',
        'Come out slowly to avoid dizziness',
        'Skip if experiencing serious eye conditions',
      ],
      duration: '5-15 min',
      repetitions: 'Hold',
      imagePath: 'assets/yoga/legs_up_wall.webp',
    ),
    YogaPose(
      name: 'Standing Side Stretch',
      description:
          'Gentle stretch that opens the sides of the body and improves breathing',
      instructions: [
        'Stand with feet hip-width apart',
        'Inhale and raise left arm overhead',
        'Exhale and lean gently to the right',
        'Keep hips centered, don\'t twist',
        'Hold for 20-30 seconds, repeat other side',
      ],
      benefits: [
        'Stretches intercostal muscles',
        'Improves breathing capacity',
        'Relieves side body tension',
        'Energizes and refreshes',
      ],
      safetyNotes: [
        'Don\'t lean too far to the side',
        'Keep both feet firmly planted',
        'Move gently without jerking',
        'Stop if feeling dizzy',
      ],
      duration: '30 sec each side',
      repetitions: '2-3 times per side',
      imagePath: 'assets/yoga/side_stretch.jpg',
    ),
    YogaPose(
      name: 'Reclining Bound Angle',
      description: 'Restorative hip opener that promotes deep relaxation',
      instructions: [
        'Lie on back, bend knees outward',
        'Bring soles of feet together',
        'Let knees fall open to sides',
        'Rest arms at sides, palms up',
        'Close eyes and relax for 5-10 minutes',
      ],
      benefits: [
        'Opens hips and groin',
        'Reduces fatigue and stress',
        'Improves circulation to pelvis',
        'Promotes deep relaxation',
      ],
      safetyNotes: [
        'Support knees with cushions if needed',
        'Place blanket under back for comfort',
        'Don\'t force knees down',
        'Come out slowly and mindfully',
      ],
      duration: '5-10 min',
      repetitions: 'Hold',
      imagePath: 'assets/yoga/bound_angle.jpg',
    ),
  ];
}
