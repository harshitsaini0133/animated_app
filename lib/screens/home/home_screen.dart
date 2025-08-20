import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../model/course.dart';
import '../../core/providers/app_providers.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/widgets/error_widget.dart';
import 'components/course_card.dart';
import 'components/secondary_course_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeProvider);
    final appState = ref.watch(appStateProvider);
    
    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
      body: SafeArea(
        bottom: false,
        child: appState.isLoading
            ? const Center(
                child: LoadingWidget(
                  type: LoadingType.circular,
                  message: 'Loading courses...',
                ),
              )
            : appState.error != null
                ? AppErrorWidget(
                    title: 'Error Loading Content',
                    message: appState.error!,
                    onRetry: () {
                      ref.read(appStateProvider.notifier).clearError();
                    },
                  )
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 40),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Books",
                                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                                  color: isDarkMode ? Colors.white : Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  // TODO: Add search functionality
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Search functionality coming soon!'),
                                      backgroundColor: Colors.blue,
                                    ),
                                  );
                                },
                                icon: Icon(
                                  Icons.search,
                                  color: isDarkMode ? Colors.white : Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: courses
                                .map(
                                  (course) => Padding(
                                    padding: const EdgeInsets.only(left: 20),
                                    child: CourseCard(
                                      title: course.title,
                                      iconSrc: course.iconSrc,
                                      color: course.color,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            "Recent",
                            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                              color: isDarkMode ? Colors.white : Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        ...recentCourses.map(
                          (course) => Padding(
                            padding: const EdgeInsets.only(
                              left: 20,
                              right: 20,
                              bottom: 20,
                            ),
                            child: SecondaryCourseCard(
                              title: course.title,
                              iconsSrc: course.iconSrc,
                              colorl: course.color,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
      ),
    );
  }
}
