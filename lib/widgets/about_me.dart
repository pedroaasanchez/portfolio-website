import 'package:flutter/material.dart';

class AboutMeSection extends StatelessWidget {
  const AboutMeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      // Giving the container a color to visually separate the section
      color: Theme.of(context).colorScheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Center(
        // ConstrainedBox is used to limit the width of the text,
        // making it more readable on very wide screens.
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'About Me',
                style: Theme.of(context)
                    .textTheme
                    .displaySmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              Text(
                "I am a passionate and driven Applied Computer Science student at HTW-Berlin with triple Brazilian, Spanish and German nationality. My journey has taken me from studying Philosophy in Brazil to software development in Berlin, providing me with a unique perspective on problem-solving.\n\n"
                "With professional experience as both a Software Developer and an IT Administrator, I enjoy building clean, valuable, and user-centric applications. I'm fluent in Portuguese, German, and English, and I am currently focused on expanding my skills in cross-platform development with Flutter to create beautiful and responsive digital experiences.",
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 18, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
