import 'package:flutter/material.dart';

class ResponsiveUtils {
  static late MediaQueryData _mediaQueryData;
  static late double screenWidth;
  static late double screenHeight;
  static late double blockSizeHorizontal;
  static late double blockSizeVertical;
  static late double safeAreaHorizontal;
  static late double safeAreaVertical;
  static late double safeBlockHorizontal;
  static late double safeBlockVertical;
  static late double devicePixelRatio;

  static void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    screenWidth = _mediaQueryData.size.width;
    screenHeight = _mediaQueryData.size.height;
    devicePixelRatio = _mediaQueryData.devicePixelRatio;
    blockSizeHorizontal = screenWidth / 100;
    blockSizeVertical = screenHeight / 100;

    safeAreaHorizontal = _mediaQueryData.padding.left + _mediaQueryData.padding.right;
    safeAreaVertical = _mediaQueryData.padding.top + _mediaQueryData.padding.bottom;
    safeBlockHorizontal = (screenWidth - safeAreaHorizontal) / 100;
    safeBlockVertical = (screenHeight - safeAreaVertical) / 100;
  }

  // Responsive width based on percentage of screen width
  static double width(double percentage) {
    return screenWidth * (percentage / 100);
  }

  // Responsive height based on percentage of screen height
  static double height(double percentage) {
    return screenHeight * (percentage / 100);
  }

  // Safe responsive width (excluding safe area)
  static double safeWidth(double percentage) {
    return (screenWidth - safeAreaHorizontal) * (percentage / 100);
  }

  // Safe responsive height (excluding safe area)
  static double safeHeight(double percentage) {
    return (screenHeight - safeAreaVertical) * (percentage / 100);
  }

  // Responsive font size with better scaling
  static double fontSize(double size) {
    double scaleFactor = screenWidth / 375;
    // Clamp scaling between 0.8 and 1.4 for better readability
    scaleFactor = scaleFactor.clamp(0.8, 1.4);
    return size * scaleFactor;
  }

  // Responsive padding/margin with device pixel ratio consideration
  static double spacing(double size) {
    double scaleFactor = screenWidth / 375;
    scaleFactor = scaleFactor.clamp(0.8, 1.3);
    return size * scaleFactor;
  }

  // Adaptive spacing based on screen density
  static double adaptiveSpacing(double size) {
    if (isSmallPhone()) return size * 0.8;
    if (isTablet()) return size * 1.2;
    if (isLargeTablet()) return size * 1.4;
    return size;
  }

  // Device type checks
  static bool isSmallPhone() => screenWidth < 375;
  static bool isPhone() => screenWidth >= 375 && screenWidth < 768;
  static bool isTablet() => screenWidth >= 768 && screenWidth < 1024;
  static bool isLargeTablet() => screenWidth >= 1024;
  static bool isLandscape() => screenWidth > screenHeight;
  
  // Screen size categories
  static String getScreenSize() {
    if (isSmallPhone()) return 'small';
    if (isPhone()) return 'medium';
    if (isTablet()) return 'large';
    return 'xlarge';
  }

  // Adaptive container height
  static double getContainerHeight(double baseHeight) {
    switch (getScreenSize()) {
      case 'small': return baseHeight * 0.8;
      case 'large': return baseHeight * 1.2;
      case 'xlarge': return baseHeight * 1.4;
      default: return baseHeight;
    }
  }

  // Adaptive icon size
  static double getIconSize(double baseSize) {
    switch (getScreenSize()) {
      case 'small': return baseSize * 0.85;
      case 'large': return baseSize * 1.25;
      case 'xlarge': return baseSize * 1.5;
      default: return baseSize;
    }
  }

  // Adaptive card width for carousels
  static double getCardWidth() {
    if (isSmallPhone()) return screenWidth * 0.85;
    if (isTablet()) return 320;
    if (isLargeTablet()) return 380;
    return screenWidth * 0.85;
  }

  // Maximum content width for large screens
  static double getMaxContentWidth() {
    if (isTablet()) return 600;
    if (isLargeTablet()) return 800;
    return screenWidth;
  }

  // Responsive grid columns
  static int getGridColumns() {
    if (isSmallPhone()) return 2;
    if (isTablet()) return 3;
    if (isLargeTablet()) return 4;
    return 2;
  }

  // Responsive button height
  static double getButtonHeight() {
    switch (getScreenSize()) {
      case 'small': return 44;
      case 'large': return 56;
      case 'xlarge': return 64;
      default: return 48;
    }
  }

  // Safe padding for different screen sizes
  static EdgeInsets getSafePadding() {
    double horizontal = adaptiveSpacing(20);
    double vertical = adaptiveSpacing(16);
    return EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical);
  }

  // Card padding based on screen size
  static EdgeInsets getCardPadding() {
    return EdgeInsets.all(adaptiveSpacing(16));
  }
}