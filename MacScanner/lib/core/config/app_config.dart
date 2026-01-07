class AppConfig {
  static const String kDateFormat = 'yyyyMMdd_HHmm';
  static const String kFilePrefix = 'scans_';
  static const String kDefaultCompanyPrefix = 'ABC123';
  static const int kDefaultPort = 22;
  
  // MLKit OCR Model Configuration
  // Defines the recommended limit for combining multiple language models
  // in the AndroidManifest.xml DEPENDENCIES meta-data
  static const int kRecommendedMlkitModelLimit = 5;
  static const String kMlkitModelLimitNote = 
      'Combining more than 5 MLKit OCR models may cause excessive APK size, '
      'memory issues on low-end devices, and slow initialization times. '
      'Each model adds approximately 10-30 MB to the APK size.';
}
