enum ItemCategory {
  audio('Audio', '🎤'),
  lighting('Lighting', '💡'),
  video('Video', '📹'),
  staging('Staging', '🪜'),
  cabling('Cabling', '🔌'),
  other('Other', '📦');

  final String label;
  final String emoji;
  const ItemCategory(this.label, this.emoji);
}

enum ShowStatus {
  planned('Planned', '📋'),
  inProgress('In Progress', '🔧'),
  completed('Completed', '✅');

  final String label;
  final String emoji;
  const ShowStatus(this.label, this.emoji);
}

class AppConstants {
  static const appName = 'CE Keeps';
  static const appVersion = '1.0.0';

  static const storageKey = 'ce_keeps_data';
  static const aiModelKey = 'gemini-2.0-flash';

  static const List<String> locations = [
    'Main Storage',
    'Sanctuary',
    'FOH',
    'Backstage',
    'Media Room',
    'Rehearsal Room',
    'Off-site',
  ];

  static const Map<ItemCategory, List<String>> equipmentSuggestions = {
    ItemCategory.audio: [
      'Microphone (Wireless)',
      'Microphone (Wired)',
      'Monitor Speaker',
      'Main Speaker',
      'Subwoofer',
      'Mixing Console',
      'DI Box',
      'XLR Cable',
      'Headphones',
      'In-ear Monitor',
      'Mic Stand',
      'Pop Filter',
      'Audio Interface',
    ],
    ItemCategory.lighting: [
      'LED Par Can',
      'Moving Head',
      'Follow Spot',
      'DMX Controller',
      'Lighting Stand',
      'Gel Frame',
      'Smoke Machine',
      'DMX Cable',
      'Power Distribution',
    ],
    ItemCategory.video: [
      'Projector',
      'Screen/Projection Screen',
      'Camera',
      'Video Switcher',
      'HDMI Cable',
      'SDI Cable',
      'Monitor/TV',
      'Video Capture Card',
      'Tripod',
      'Stream Deck',
    ],
    ItemCategory.staging: [
      'Stage Riser',
      'Platform',
      'Pipe & Drape',
      'Barricade',
      'Cable Ramp',
      'Gaffer Tape',
    ],
    ItemCategory.cabling: [
      'Power Cable (C13)',
      'Power Cable (C14)',
      'Extension Cord',
      'Power Strip',
      'Ethernet Cable',
      'XLR Cable (25ft)',
      'XLR Cable (50ft)',
      'Speaker Cable',
      'Tie Line',
    ],
    ItemCategory.other: [
      'iPad/Tablet',
      'Walkie Talkie',
      'Tool Kit',
      'Batteries (AA)',
      'Batteries (9V)',
      'Adapter/Converter',
      'Rack Case',
    ],
  };
}
