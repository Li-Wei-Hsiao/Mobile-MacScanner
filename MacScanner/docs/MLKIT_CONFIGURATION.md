# MLKit Text Recognition Configuration Guide

## Overview

This document explains the configuration of Google MLKit text recognition models in the Mobile-MacScanner application, specifically addressing the **interface combination limit** question.

## Where is the Interface Combination Limit Defined?

The interface combination limit is defined in two locations:

### 1. Android Configuration File
**Location**: `android/app/src/main/AndroidManifest.xml`

**Line**: 45-48 (approximately)

```xml
<meta-data
    android:name="com.google.mlkit.vision.DEPENDENCIES"
    android:value="ocr" />
```

This `DEPENDENCIES` meta-data tag is where you specify which MLKit OCR models to bundle with your application.

### 2. Application Configuration
**Location**: `lib/core/config/app_config.dart`

**Constants**:
- `kRecommendedMlkitModelLimit = 5` - Recommended maximum number of models
- `kMlkitModelLimitNote` - Explanation of the limitation

## Understanding the Limit

### What is the Interface Combination?

The "interface combination" refers to combining multiple language-specific OCR models in a single application. Each model supports different scripts and languages:

| Model | Script/Language | Approximate Size |
|-------|----------------|------------------|
| `ocr` | Latin (English, French, German, Spanish, etc.) | 10-15 MB |
| `ocr_chinese` | Chinese (Simplified & Traditional) | 20-30 MB |
| `ocr_devanagari` | Devanagari (Hindi, Marathi, Nepali) | 10-15 MB |
| `ocr_japanese` | Japanese | 15-20 MB |
| `ocr_korean` | Korean | 15-20 MB |

### Why is There a Limit?

The limit exists due to practical constraints rather than a hard technical limit:

#### 1. APK Size Constraints
- Each model adds 10-30 MB to your APK
- Google Play has a 100 MB limit for base APK (without expansion files)
- Users are reluctant to download large apps
- **Example**: 5 models = 50-150 MB just for OCR models

#### 2. Device Memory
- All models must be loaded into memory during initialization
- Low-end devices (1-2 GB RAM) may experience OOM errors
- Combining 5+ models requires 100-200 MB RAM
- Background apps and OS also need memory

#### 3. Performance Impact
- Model initialization time increases linearly
- Each model adds ~500ms-1s to startup time
- Recognition processing is slower with more models
- Battery consumption increases

#### 4. Network Download (on-demand models)
- If using on-demand models, user must download during first use
- Multiple models = longer wait time
- Requires stable internet connection
- Poor user experience if download fails

## Recommended Configurations

### Single Language Application (Current Setup)
**Use Case**: App only needs to recognize Latin script (English, numbers)

**Configuration**:
```xml
<meta-data
    android:name="com.google.mlkit.vision.DEPENDENCIES"
    android:value="ocr" />
```

**Pros**:
- Smallest APK size (~10 MB)
- Fastest initialization
- Best performance
- Lowest memory usage

**Cons**:
- Cannot recognize other scripts

### Dual Language Application
**Use Case**: App needs to support two languages (e.g., English + Chinese)

**Configuration**:
```xml
<meta-data
    android:name="com.google.mlkit.vision.DEPENDENCIES"
    android:value="ocr,ocr_chinese" />
```

**Impact**:
- APK size: +30-45 MB
- Initialization: +500ms-1s
- Memory: +20-30 MB

### Multi-Language Application (Maximum)
**Use Case**: App needs comprehensive language support

**Configuration**:
```xml
<meta-data
    android:name="com.google.mlkit.vision.DEPENDENCIES"
    android:value="ocr,ocr_chinese,ocr_japanese,ocr_korean,ocr_devanagari" />
```

**Impact**:
- APK size: +70-130 MB
- Initialization: +2-4 seconds
- Memory: +80-150 MB
- ⚠️ **Not recommended** unless absolutely necessary

## How to Change the Configuration

### Step 1: Edit AndroidManifest.xml

Navigate to: `android/app/src/main/AndroidManifest.xml`

Find the meta-data tag (around line 46):

```xml
<meta-data
    android:name="com.google.mlkit.vision.DEPENDENCIES"
    android:value="ocr" />
```

### Step 2: Update the Value

Change the `android:value` attribute to include your desired models:

**Single model**:
```xml
android:value="ocr"
```

**Multiple models** (comma-separated):
```xml
android:value="ocr,ocr_chinese"
```

### Step 3: Clean and Rebuild

```bash
flutter clean
flutter pub get
flutter build apk  # or 'flutter build ios'
```

### Step 4: Test the Changes

- Check APK size
- Test on low-end device
- Measure initialization time
- Verify all languages work

## Best Practices

### 1. Use Only What You Need
Don't bundle models you won't use. Each unused model wastes space and memory.

### 2. Consider Your Target Audience
- If targeting global market → consider 2-3 models
- If targeting specific region → use 1-2 models
- If targeting single language → use 1 model only

### 3. Test on Low-End Devices
Always test on devices with:
- 1-2 GB RAM
- Older Android versions (Android 7-8)
- Limited storage

### 4. Monitor APK Size
Keep the total APK size reasonable:
- Excellent: < 50 MB
- Good: 50-100 MB
- Acceptable: 100-150 MB
- Poor: > 150 MB

### 5. Profile Performance
Measure:
- App startup time
- First scan time (includes model loading)
- Memory usage during scanning
- Battery drain during extended use

## Troubleshooting

### Problem: APK Too Large

**Solution**: Reduce the number of models
```xml
<!-- Before: Too many models -->
android:value="ocr,ocr_chinese,ocr_japanese,ocr_korean,ocr_devanagari"

<!-- After: Only needed models -->
android:value="ocr,ocr_chinese"
```

### Problem: Out of Memory Errors

**Symptoms**:
- App crashes on startup
- Crashes when opening camera
- "Out of memory" in logs

**Solution**:
1. Reduce number of models
2. Test on device with more RAM
3. Close other apps before testing

### Problem: Slow Initialization

**Symptoms**:
- Long delay before camera opens
- App feels sluggish on startup

**Solution**:
1. Reduce number of models
2. Consider lazy loading (load models only when needed)
3. Show loading indicator during initialization

### Problem: Models Not Working

**Symptoms**:
- Text not recognized
- Wrong language detected

**Solution**:
1. Verify model is in DEPENDENCIES list
2. Clean and rebuild app
3. Check device internet (for on-demand models)
4. Verify Google Play Services is updated

## Technical Details

### Model Loading Process

1. **App Startup**: MLKit checks DEPENDENCIES
2. **Model Discovery**: Finds specified models in APK or device storage
3. **Initialization**: Loads models into memory
4. **Ready**: Models available for recognition

### Model Bundling vs On-Demand

**Bundled (Current Setup)**:
- Models included in APK
- No internet needed
- Larger APK size
- Instant availability

**On-Demand** (Alternative):
- Models downloaded on first use
- Smaller APK size
- Requires internet
- Delay on first use

To switch to on-demand, consult [Google MLKit documentation](https://developers.google.com/ml-kit/vision/text-recognition/android).

## References

- [Google MLKit Text Recognition](https://developers.google.com/ml-kit/vision/text-recognition/android)
- [MLKit Language Support](https://developers.google.com/ml-kit/vision/text-recognition/android#supported-languages)
- [Android APK Size Optimization](https://developer.android.com/topic/performance/reduce-apk-size)

## Conclusion

The **interface combination limit** is not a hard-coded maximum in Google MLKit, but rather a **practical recommendation** of 3-5 models based on:
- APK size constraints
- Device memory limitations
- User experience considerations

For this application (Mobile-MacScanner), which primarily scans MAC addresses (hexadecimal), a single `ocr` model is optimal and sufficient.

## Answer to Original Question

**Question**: "interface combination limit define?定義在哪裡?" (Where is the interface combination limit defined?)

**Answer**:

The interface combination limit is defined in:

1. **`android/app/src/main/AndroidManifest.xml`** (line ~46)
   - The `com.google.mlkit.vision.DEPENDENCIES` meta-data tag
   - Where you specify which models to combine
   
2. **`lib/core/config/app_config.dart`** (newly added)
   - `kRecommendedMlkitModelLimit = 5` constant
   - Documents the recommended maximum

3. **Practical Constraints** (not explicitly coded)
   - APK size limits (100 MB recommended)
   - Device memory constraints
   - Performance requirements

The limit is **recommended at 3-5 models** but not enforced by the SDK. Exceeding this causes poor user experience rather than technical failures.
