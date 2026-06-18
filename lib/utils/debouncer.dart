import 'dart:async';
import 'package:flutter/material.dart';

class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({required this.delay});

  void run(VoidCallback action) {
    // 1. Cancel the previous timer if the user is still typing
    _timer?.cancel(); 
    
    // 2. Start a fresh timer. The action only runs if the timer completes.
    _timer = Timer(delay, action); 
  }

  // Always clean up the timer when disposing components
  void dispose() {
    _timer?.cancel();
  }
}