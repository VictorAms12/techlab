import 'package:flutter/material.dart';

IconData courseIcon(String id) => switch (id) {
      'it_ops' => Icons.dns_rounded,
      'architecture' => Icons.memory_rounded,
      'database' => Icons.storage_rounded,
      'java_poo' => Icons.coffee_rounded,
      'java_ds' => Icons.account_tree_rounded,
      _ => Icons.school_rounded,
    };

Color courseAccent(String id) => switch (id) {
      'it_ops' => const Color(0xFF38BDF8),
      'architecture' => const Color(0xFF22D3EE),
      'database' => const Color(0xFF34D399),
      'java_poo' => const Color(0xFFF59E0B),
      'java_ds' => const Color(0xFFA78BFA),
      _ => const Color(0xFF38BDF8),
    };
