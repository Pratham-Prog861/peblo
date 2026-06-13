// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_strings.dart';
import 'core/services/storage_service.dart';
import 'features/quiz/quiz_state.dart';
import 'features/story/story_state.dart';
import 'widgets/buddy_widget.dart';
import 'widgets/progress_indicator.dart';
import 'widgets/quiz_section.dart';
import 'widgets/story_card.dart';

void main() async {
  // Ensure Flutter engine is bound
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize SharedPreferences for caching
  final sharedPrefs = await SharedPreferences.getInstance();
  final storageService = StorageService(sharedPrefs);

  runApp(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(storageService),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryPurple,
          primary: AppColors.primaryPurple,
          secondary: AppColors.primaryPink,
          surface: AppColors.backgroundLight,
        ),
        fontFamily: 'Outfit', // child-friendly rounded sans-serif
      ),
      home: const StoryBuddyScreen(),
    );
  }
}

class StoryBuddyScreen extends ConsumerWidget {
  const StoryBuddyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storyState = ref.watch(storyStateProvider);
    final quizState = ref.watch(quizStateProvider);

    final isAudioError = storyState.audioState == AudioState.error;

    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFEFEEFC), // Soft purple tint
                  Color(0xFFF7F6FC),
                  Colors.white,
                ],
              ),
            ),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 16),
                  
                  // Playful Peblo Header
                  _buildHeader(context, ref),
                  
                  const SizedBox(height: 18),
                  
                  // Progress Indicator
                  const LearningJourneyProgress()
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: -0.1, end: 0, duration: 400.ms, curve: Curves.easeOut),
                  
                  const SizedBox(height: 24),
                  
                  // AI Buddy Section
                  const BuddyWidget(),
                  
                  const SizedBox(height: 20),
                  
                  // Story Selector Carousel
                  _buildStorySelector(context, ref, storyState),
                  
                  const SizedBox(height: 20),
                  
                  // Story Card
                  const StoryCard(),
                  
                  const SizedBox(height: 20),
                  
                  // Play Narration Action Button / Loader
                  _buildActionButton(context, ref, storyState),
                  
                  // Narration Error UI
                  if (isAudioError) ...[
                    const SizedBox(height: 16),
                    _buildErrorCard(context, ref, storyState.errorMessage),
                  ],
                  
                  // Quiz Section
                  if (quizState.isVisible) ...[
                    const SizedBox(height: 16),
                    const QuizSection(),
                  ],
                  
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Brand Title
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppColors.brightYellow,
                shape: BoxShape.circle,
              ),
              child: const Text(
                '🤖',
                style: TextStyle(fontSize: 20),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'peblo'.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primaryPurple,
                    letterSpacing: 2.0,
                  ),
                ),
                const Text(
                  'Story Buddy',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ],
        ),
        
        // Administrative settings button to live-edit JSON
        IconButton(
          onPressed: () => _showEditorBottomSheet(context, ref),
          icon: const Icon(
            Icons.tune_rounded,
            color: AppColors.primaryPurple,
          ),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            elevation: 2,
            shadowColor: Colors.black12,
            padding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    WidgetRef ref,
    StoryState state,
  ) {
    final bool isPlaying = state.audioState == AudioState.playing;
    final bool isPreparing = state.audioState == AudioState.preparing;

    if (isPreparing) {
      return Container(
        height: 60,
        alignment: Alignment.center,
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.primaryPurple,
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Pip is warming up...',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryPurple,
              ),
            ),
          ],
        ),
      );
    }

    // Interactive button with scale pulse when playing
    return Animate(
      onPlay: (controller) {
        if (isPlaying) {
          controller.repeat(reverse: true);
        } else {
          controller.stop();
        }
      },
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          gradient: isPlaying
              ? const LinearGradient(
                  colors: [AppColors.primaryPink, Color(0xFFFF4D4D)],
                )
              : const LinearGradient(
                  colors: [AppColors.primaryPurple, AppColors.primaryPink],
                ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: (isPlaying ? AppColors.primaryPink : AppColors.primaryPurple)
                  .withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 8),
            )
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              final notifier = ref.read(storyStateProvider.notifier);
              if (isPlaying) {
                notifier.stopReading();
              } else {
                notifier.readMeAStory();
              }
            },
            borderRadius: BorderRadius.circular(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isPlaying ? Icons.stop_rounded : Icons.volume_up_rounded,
                  color: Colors.white,
                  size: 24,
                ),
                const SizedBox(width: 10),
                Text(
                  isPlaying ? 'Stop Reading' : 'Read Me A Story',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).scale(
      begin: const Offset(1.0, 1.0),
      end: const Offset(1.03, 1.03),
      duration: 1.seconds,
      curve: Curves.easeInOut,
    );
  }

  Widget _buildErrorCard(BuildContext context, WidgetRef ref, String? error) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.wrongRed.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.wrongRed.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            error ?? 'Pip couldn\'t read the story right now.',
            style: const TextStyle(
              color: AppColors.wrongRed,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              ref.read(storyStateProvider.notifier).readMeAStory();
            },
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.wrongRed,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  /// Interactive editor dialog allowing testing of local caching
  /// and custom quiz sizes (3, 4, 5 options) live in the UI.
  void _showEditorBottomSheet(BuildContext context, WidgetRef ref) {
    final storyNotifier = ref.read(storyStateProvider.notifier);
    final quizNotifier = ref.read(quizStateProvider.notifier);
    
    final storyTextCtrl = TextEditingController(text: ref.read(storyStateProvider).storyText);
    
    // Format JSON with indentation for the editor
    final storage = ref.read(storageServiceProvider);
    final quizJsonCtrl = TextEditingController(text: storage.getQuizJson());
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(
                  children: [
                    Icon(Icons.edit_note_rounded, color: AppColors.primaryPurple, size: 28),
                    SizedBox(width: 10),
                    Text(
                      'Content Manager',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Change story text or write a custom quiz JSON. The renderer dynamically supports 3, 4, or 5 options!',
                  style: TextStyle(fontSize: 13, color: AppColors.textLight),
                ),
                const SizedBox(height: 18),
                
                // Story Editor
                const Text(
                  'Story Text',
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: storyTextCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Enter story text...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Quiz JSON Editor
                const Text(
                  'Quiz JSON Config',
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: quizJsonCtrl,
                  maxLines: 6,
                  style: const TextStyle(fontFamily: 'Courier', fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Enter quiz JSON...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
                const SizedBox(height: 20),
                
                // Action buttons
                Row(
                  children: [
                    // Reset defaults
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          await storage.clearCache();
                          storyNotifier.selectStory(0); // Switches back to first story as default
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Reverted to default Peblo story and quiz!')),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          side: const BorderSide(color: AppColors.primaryPurple),
                        ),
                        child: const Text('Reset Defaults'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    
                    // Save Changes
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          try {
                            // Update Story Text
                            await storyNotifier.updateStory(storyTextCtrl.text);
                            // Update Quiz JSON
                            await quizNotifier.updateQuizJson(quizJsonCtrl.text);
                            
                            if (!context.mounted) return;
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Story and quiz updated successfully!')),
                            );
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Error: Invalid JSON format!'),
                                backgroundColor: AppColors.wrongRed,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryPurple,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('Save Changes'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStorySelector(
    BuildContext context,
    WidgetRef ref,
    StoryState state,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4.0, bottom: 10.0),
          child: Text(
            'Choose Your Adventure!',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              fontFamily: 'Outfit',
            ),
          ),
        ),
        SizedBox(
          height: 56,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: AppStrings.stories.length,
            itemBuilder: (context, index) {
              final story = AppStrings.stories[index];
              final isSelected = (state.selectedStoryIndex ?? 0) == index;

              return Padding(
                padding: const EdgeInsets.only(right: 12.0, bottom: 4),
                child: InkWell(
                  onTap: () {
                    ref.read(storyStateProvider.notifier).selectStory(index);
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primaryPurple : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryPurple
                            : AppColors.primaryPurple.withOpacity(0.12),
                        width: 2.0,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.primaryPurple.withOpacity(0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              )
                            ]
                          : [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.015),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              )
                            ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          story.icon,
                          style: const TextStyle(fontSize: 20),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          story.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w700,
                            color: isSelected ? Colors.white : AppColors.textDark,
                            fontFamily: 'Outfit',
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
      ],
    );
  }
}
