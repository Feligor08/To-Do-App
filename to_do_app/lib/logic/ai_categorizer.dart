// lib/logic/ai_categorizer.dart

class AICategorizer {
  /// Analysiert den Aufgabentext und gibt die passende Kategorie zurück
  static String detectCategory(String taskTitle) {
    // Wandelt alles in Kleinbuchstaben um, damit die Suche einfacher ist
    final text = taskTitle.toLowerCase();

    // Kategorie: Ausbildung & IT
    if (text.contains('lernen') || 
        text.contains('code') || 
        text.contains('react') || 
        text.contains('javascript') || 
        text.contains('klausur')) {
      return 'Ausbildung & IT';
    }

    // Kategorie: Freizeit & Gaming
    if (text.contains('zocken') || 
        text.contains('roblox') || 
        text.contains('discord') || 
        text.contains('quest') || 
        text.contains('vr')) {
      return 'Freizeit & Gaming';
    }

    // Kategorie: Einkäufe
    if (text.contains('kaufen') || 
        text.contains('einkaufen') || 
        text.contains('supermarkt')) {
      return 'Einkauf';
    }

    // Kategorie: Beziehung & Soziales
    if (text.contains('geschenk') || 
        text.contains('jasmin') || 
        text.contains('treffen') || 
        text.contains('kino')) {
      return 'Beziehung & Soziales';
    }

    // Standard-Kategorie
    return 'Allgemein';
  }
}