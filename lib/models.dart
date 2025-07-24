import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class DiaryEntry {
  final String title;
  final String content;
  final String date;

  DiaryEntry({required this.title, required this.content, required this.date});

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      'date': date,
    };
  }

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      title: json['title'],
      content: json['content'],
      date: json['date'],
    );
  }
}

enum TechStack {
  angular,
  c,
  csharp,
  cpp,
  css,
  dart,
  django,
  dotnet,
  express,
  firebase,
  flask,
  go,
  graphql,
  html,
  java,
  javascript,
  kotlin,
  laravel,
  mongodb,
  mysql,
  nextjs,
  nodejs,
  nuxtjs,
  php,
  postgresql,
  python,
  rails,
  react,
  redis,
  ruby,
  rust,
  spring,
  sqlite,
  svelte,
  swift,
  tailwind,
  typescript,
  vue,
  other,
}

Map<TechStack, IconData> techStackIcons = {
  TechStack.angular: FontAwesomeIcons.angular,
  TechStack.c: FontAwesomeIcons.c,
  TechStack.csharp: FontAwesomeIcons.code,
  TechStack.cpp: FontAwesomeIcons.cuttlefish,
  TechStack.css: FontAwesomeIcons.css3Alt,
  TechStack.dart: FontAwesomeIcons.code,
  TechStack.django: FontAwesomeIcons.python,
  TechStack.dotnet: FontAwesomeIcons.microsoft,
  TechStack.express: FontAwesomeIcons.nodeJs,
  TechStack.firebase: FontAwesomeIcons.fire,
  TechStack.flask: FontAwesomeIcons.flask,
  TechStack.go: FontAwesomeIcons.golang,
  TechStack.graphql: FontAwesomeIcons.projectDiagram,
  TechStack.html: FontAwesomeIcons.html5,
  TechStack.java: FontAwesomeIcons.java,
  TechStack.javascript: FontAwesomeIcons.js,
  TechStack.kotlin: FontAwesomeIcons.code,
  TechStack.laravel: FontAwesomeIcons.laravel,
  TechStack.mongodb: FontAwesomeIcons.database,
  TechStack.mysql: FontAwesomeIcons.database,
  TechStack.nextjs: FontAwesomeIcons.react,
  TechStack.nodejs: FontAwesomeIcons.nodeJs,
  TechStack.nuxtjs: FontAwesomeIcons.vuejs,
  TechStack.php: FontAwesomeIcons.php,
  TechStack.postgresql: FontAwesomeIcons.database,
  TechStack.python: FontAwesomeIcons.python,
  TechStack.rails: FontAwesomeIcons.gem,
  TechStack.react: FontAwesomeIcons.react,
  TechStack.redis: FontAwesomeIcons.database,
  TechStack.ruby: FontAwesomeIcons.gem,
  TechStack.rust: FontAwesomeIcons.code,
  TechStack.spring: FontAwesomeIcons.leaf,
  TechStack.sqlite: FontAwesomeIcons.database,
  TechStack.svelte: FontAwesomeIcons.code,
  TechStack.swift: FontAwesomeIcons.swift,
  TechStack.tailwind: FontAwesomeIcons.wind,
  TechStack.typescript: FontAwesomeIcons.code,
  TechStack.vue: FontAwesomeIcons.vuejs,
  TechStack.other: FontAwesomeIcons.codeBranch,
};

Map<TechStack, String> techStackNames = {
  TechStack.angular: 'Angular',
  TechStack.c: 'C',
  TechStack.csharp: 'C#',
  TechStack.cpp: 'C++',
  TechStack.css: 'CSS',
  TechStack.dart: 'Dart',
  TechStack.django: 'Django',
  TechStack.dotnet: '.NET',
  TechStack.express: 'Express',
  TechStack.firebase: 'Firebase',
  TechStack.flask: 'Flask',
  TechStack.go: 'Go',
  TechStack.graphql: 'GraphQL',
  TechStack.html: 'HTML',
  TechStack.java: 'Java',
  TechStack.javascript: 'JavaScript',
  TechStack.kotlin: 'Kotlin',
  TechStack.laravel: 'Laravel',
  TechStack.mongodb: 'MongoDB',
  TechStack.mysql: 'MySQL',
  TechStack.nextjs: 'Next.js',
  TechStack.nodejs: 'Node.js',
  TechStack.nuxtjs: 'Nuxt.js',
  TechStack.php: 'PHP',
  TechStack.postgresql: 'PostgreSQL',
  TechStack.python: 'Python',
  TechStack.rails: 'Rails',
  TechStack.react: 'React',
  TechStack.redis: 'Redis',
  TechStack.ruby: 'Ruby',
  TechStack.rust: 'Rust',
  TechStack.spring: 'Spring',
  TechStack.sqlite: 'SQLite',
  TechStack.svelte: 'Svelte',
  TechStack.swift: 'Swift',
  TechStack.tailwind: 'Tailwind',
  TechStack.typescript: 'TypeScript',
  TechStack.vue: 'Vue',
  TechStack.other: 'Other',
};

class CodingSession {
  final String duration;
  final int durationMinutes;
  final String notes;
  final String noteTitle;
  final String date;
  final TechStack techStack;

  CodingSession({
    required this.duration,
    required this.durationMinutes,
    required this.notes,
    required this.noteTitle,
    required this.date,
    required this.techStack,
  });

  Map<String, dynamic> toJson() {
    return {
      'duration': duration,
      'durationMinutes': durationMinutes,
      'notes': notes,
      'noteTitle': noteTitle,
      'date': date,
      'techStack': techStack.index,
    };
  }

  factory CodingSession.fromJson(Map<String, dynamic> json) {
    return CodingSession(
      duration: json['duration'],
      durationMinutes: json['durationMinutes'],
      notes: json['notes'],
      noteTitle: json['noteTitle'],
      date: json['date'],
      techStack: TechStack.values[json['techStack'] ?? TechStack.other.index],
    );
  }
} 