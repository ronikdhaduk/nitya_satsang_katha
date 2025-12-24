import 'dart:developer';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;
import 'package:nitya_satsang_katha/view/home/home_page.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../view_model/grantha_view_model/grantha_view_model.dart';

class HtmlHighlighterProvider extends ChangeNotifier {
  static const MethodChannel _channel = MethodChannel("com.example.nitya_satsang_katha/highlight");

  static const double MAX_SURFACE_HEIGHT = 15000.0;
  static const int MAX_HTML_SIZE = 5000000;
  static const int MAX_PLAIN_TEXT_SIZE = 5000000;

  WebViewController? _webViewController;
  String _plainText = "";
  List<List<dynamic>> _highlightRanges = [];
  List<List<dynamic>> _underlineRanges = [];
  TextSelection _currentSelection = const TextSelection.collapsed(offset: -1);
  bool _isLoading = true;
  bool _isDisposed = false;
  bool _isInitialized = false;
  bool _hasWebViewCrashed = false;
  bool _isContentTooLarge = false;
  int _crashCount = 0;
  double _webViewHeight = 100.0;
  double _requestedHeight = 100.0;
  List<int> _htmlToPlainTextMap = [];
  String? selectedTextStr;
  OverlayEntry? _overlayEntry;

  // Style settings
  bool _showUnderlineWithHighlight = true;
  Color _underlineColor = Colors.red;
  double _underlineThickness = 2.0;
  TextDecorationStyle _underlineStyle = TextDecorationStyle.solid;

  // Parameters from widget
  String _currentHtmlText = "";
  String _currentDocumentKey = "";
  double _currentTextSize = 18.0;
  String _currentTextAlign = "justify";

  // Current action mode
  TextDecorationType _currentTextDecorationType = TextDecorationType.highlight;

  // Getters
  WebViewController? get webViewController => _webViewController;

  bool get isLoading => _isLoading;

  bool get hasWebViewCrashed => _hasWebViewCrashed;

  bool get isContentTooLarge => _isContentTooLarge;

  bool get isInitialized => _isInitialized;

  double get webViewHeight => _webViewHeight;

  TextSelection get currentSelection => _currentSelection;

  String? get selectedText => selectedTextStr;

  List<List<dynamic>> get highlightRanges => _highlightRanges;

  List<List<dynamic>> get underlineRanges => _underlineRanges;

  int get crashCount => _crashCount;

  bool get showUnderlineWithHighlight => _showUnderlineWithHighlight;

  Color get underlineColor => _underlineColor;

  double get underlineThickness => _underlineThickness;

  TextDecorationStyle get underlineStyle => _underlineStyle;

  TextDecorationType get currentTextDecorationType => _currentTextDecorationType;

  // Colors for highlights
  final List<Color> colors = [
    Colors.yellow,
    Colors.orange,
    Colors.green,
    Colors.pink,
    Colors.blue,
    Colors.red,
  ];

  // Underline styles
  final List<TextDecorationStyle> underlineStyles = [
    TextDecorationStyle.solid,
    TextDecorationStyle.dashed,
    TextDecorationStyle.dotted,
    TextDecorationStyle.double,
    TextDecorationStyle.wavy,
  ];

  // Underline colors
  final List<Color> underlineColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.purple,
    Colors.orange,
    Colors.black,
  ];

  void setTextDecorationType(TextDecorationType type) {
    _currentTextDecorationType = type;
    notifyListeners();
  }

  void updateUnderlineSettings({
    bool? showUnderline,
    Color? underlineColor,
    double? thickness,
    TextDecorationStyle? style,
  }) {
    if (_isDisposed) return;

    bool needsReload = false;

    if (showUnderline != null && showUnderline != _showUnderlineWithHighlight) {
      _showUnderlineWithHighlight = showUnderline;
      needsReload = true;
    }

    if (underlineColor != null && underlineColor != _underlineColor) {
      _underlineColor = underlineColor;
      needsReload = true;
    }

    if (thickness != null && thickness != _underlineThickness) {
      _underlineThickness = thickness;
      needsReload = true;
    }

    if (style != null && style != _underlineStyle) {
      _underlineStyle = style;
      needsReload = true;
    }

    if (needsReload && !_isContentTooLarge && !_hasWebViewCrashed) {
      _loadHtmlContent();
    }

    notifyListeners();
  }

  void updateTextSize(double newSize) {
    if (_isDisposed) return;
    _currentTextSize = newSize;
    if (!_isContentTooLarge && !_hasWebViewCrashed) {
      _loadHtmlContent();
    }
    notifyListeners();
  }

  void updateTextAlign(TextAlign newAlign) {
    if (_isDisposed) return;
    _currentTextAlign = _convertTextAlignToString(newAlign);
    if (!_isContentTooLarge && !_hasWebViewCrashed) {
      _loadHtmlContent();
    }
    notifyListeners();
  }

  String _convertTextAlignToString(TextAlign align) {
    switch (align) {
      case TextAlign.left:
        return 'left';
      case TextAlign.right:
        return 'right';
      case TextAlign.center:
        return 'center';
      case TextAlign.justify:
        return 'justify';
      default:
        return 'justify';
    }
  }

  Future<void> initialize({
    required String htmlText,
    required String documentKey,
    required double textSize,
    required TextAlign textAlign,
    bool showUnderlineWithHighlight = true,
    Color underlineColor = Colors.red,
    double underlineThickness = 2.0,
    TextDecorationStyle underlineStyle = TextDecorationStyle.solid,
  }) async {
    _currentHtmlText = htmlText;
    _currentDocumentKey = documentKey;
    _currentTextSize = textSize;
    _currentTextAlign = _convertTextAlignToString(textAlign);
    _showUnderlineWithHighlight = showUnderlineWithHighlight;
    _underlineColor = underlineColor;
    _underlineThickness = underlineThickness;
    _underlineStyle = underlineStyle;

    _checkContentSize();

    if (!_isContentTooLarge) {
      await _initWebViewController();
      await _safeInitialize();
    }
  }

  void _checkContentSize() {
    final htmlSize = _currentHtmlText.length;
    FirebaseCrashlytics.instance.setCustomKey('html_size_bytes', htmlSize);

    if (htmlSize > MAX_HTML_SIZE) {
      log("⚠️ HTML content too large: $htmlSize bytes");
      FirebaseCrashlytics.instance.log('HTML content too large: $htmlSize bytes');
      _isContentTooLarge = true;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _initWebViewController() async {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..addJavaScriptChannel(
        'FlutterChannel',
        onMessageReceived: (JavaScriptMessage message) {
          if (_isDisposed) return;
          _handleTextSelectionFromJS(message.message);
        },
      )
      ..addJavaScriptChannel(
        'HeightChannel',
        onMessageReceived: (JavaScriptMessage message) {
          if (_isDisposed) return;
          _handleHeightUpdate(message.message);
        },
      )
      ..addJavaScriptChannel(
        'DebugChannel',
        onMessageReceived: (JavaScriptMessage message) {
          log("🐛 DEBUG: ${message.message}");
        },
      )
      ..addJavaScriptChannel(
        'CrashReport',
        onMessageReceived: (JavaScriptMessage message) {
          _logCrashlyticsError("JavaScript Error", Exception(message.message), StackTrace.current);
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.startsWith('data:text/html')) {
              return NavigationDecision.navigate;
            }
            if (request.url.startsWith('http://') || request.url.startsWith('https://')) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onPageFinished: (String url) {
            if (_isDisposed) return;
            _injectHeightCheck();
            _isInitialized = true;
            _hasWebViewCrashed = false;
            notifyListeners();
          },
          onWebResourceError: (WebResourceError error) {
            log("⚠️ WebView Resource Error: ${error.description}");
            _handleWebViewError(error);
          },
        ),
      );
  }

  Future<void> _safeInitialize() async {
    try {
      _plainText = _extractPlainTextWithMapping(_currentHtmlText, _htmlToPlainTextMap);

      if (_plainText.length > MAX_PLAIN_TEXT_SIZE) {
        log("⚠️ Plain text too large: ${_plainText.length} chars");
        FirebaseCrashlytics.instance.log('Plain text too large: ${_plainText.length} chars');
        _isContentTooLarge = true;
        _isLoading = false;
        notifyListeners();
        return;
      }

      await _initializeHighlights();
      await _initializeUnderlines();
    } catch (e) {
      log("Error in initialization: $e");
      _logCrashlyticsError("Initialization Error", e, StackTrace.current);
      _isLoading = false;
      notifyListeners();
    }
  }

  String _extractPlainTextWithMapping(String html, List<int> mapping) {
    mapping.clear();
    final doc = html_parser.parse(html);
    final buffer = StringBuffer();

    void traverse(dom.Node node) {
      if (node.nodeType == dom.Node.TEXT_NODE) {
        final text = node.text ?? '';
        for (int i = 0; i < text.length; i++) {
          mapping.add(buffer.length);
        }
        buffer.write(text);
      } else if (node.nodeType == dom.Node.ELEMENT_NODE) {
        for (var child in node.nodes) {
          traverse(child);
        }
      }
    }

    if (doc.body != null) {
      traverse(doc.body!);
    }

    return buffer.toString();
  }

  Future<void> _initializeHighlights() async {
    if (_isDisposed || _isContentTooLarge) return;

    _isLoading = true;
    notifyListeners();

    try {
      await _channel.invokeMethod("setDocumentKey", {
        "documentKey": _currentDocumentKey,
      });

      final result = await _channel.invokeMethod("getHighlights", {
        "documentKey": _currentDocumentKey,
      });

      if (_isDisposed) return;
      _setHighlightsFromPlatformResult(result);
    } catch (e) {
      debugPrint("Failed to initialize highlights: $e");
      _logCrashlyticsError("Highlight Init Error", e, StackTrace.current);
    }
  }

  Future<void> _initializeUnderlines() async {
    if (_isDisposed || _isContentTooLarge) return;

    try {
      final result = await _channel.invokeMethod("getUnderlines", {
        "documentKey": _currentDocumentKey,
      });

      if (_isDisposed) return;
      _setUnderlinesFromPlatformResult(result);
    } catch (e) {
      debugPrint("Failed to initialize underlines: $e");
      _logCrashlyticsError("Underline Init Error", e, StackTrace.current);
    } finally {
      if (!_isDisposed) {
        _isLoading = false;
        _loadHtmlContent();
        notifyListeners();
      }
    }
  }

  void _setHighlightsFromPlatformResult(dynamic result) {
    if (_isDisposed) return;

    if (result == null) {
      _highlightRanges = [];
      return;
    }

    try {
      final List<List<dynamic>> parsed = (result as List).map<List<dynamic>>((e) {
        return List<dynamic>.from(e);
      }).toList();

      _highlightRanges = parsed;
      log("✅ Loaded ${_highlightRanges.length} highlight ranges");
    } catch (ex) {
      debugPrint("Failed parsing highlights result: $ex");
      _logCrashlyticsError("Highlight Parse Error", ex, StackTrace.current);
      _highlightRanges = [];
    }
  }

  void _setUnderlinesFromPlatformResult(dynamic result) {
    if (_isDisposed) return;

    if (result == null) {
      _underlineRanges = [];
      return;
    }

    try {
      final List<List<dynamic>> parsed = (result as List).map<List<dynamic>>((e) {
        return List<dynamic>.from(e);
      }).toList();

      _underlineRanges = parsed;
      log("✅ Loaded ${_underlineRanges.length} underline ranges");
    } catch (ex) {
      debugPrint("Failed parsing underlines result: $ex");
      _logCrashlyticsError("Underline Parse Error", ex, StackTrace.current);
      _underlineRanges = [];
    }
  }

  void _handleHeightUpdate(String heightString) {
    if (_isDisposed) return;

    try {
      double newHeight = double.tryParse(heightString) ?? 0.0;
      _requestedHeight = newHeight;

      final bool jsCapped = (newHeight >= MAX_SURFACE_HEIGHT - 1);
      const double SAFE_RENDER_HEIGHT = 5000.0;
      const double HARD_CAP = 15000.0;

      if (newHeight > HARD_CAP) {
        newHeight = HARD_CAP;
      }

      if (jsCapped) {
        log("⚠️ JS reported capped height. Switching to fallback mode.");
        _isContentTooLarge = true;
        _isLoading = false;
        notifyListeners();
        return;
      }

      final double finalHeight = newHeight.clamp(100.0, SAFE_RENDER_HEIGHT);

      if ((finalHeight - _webViewHeight).abs() > 1) {
        _webViewHeight = finalHeight;
        notifyListeners();
        log("📏 WebView height updated: $_webViewHeight");
      }
    } catch (e) {
      log("Error parsing height: $e");
      _logCrashlyticsError("Height Parse Error", e, StackTrace.current);
      _webViewHeight = 500.0;
      notifyListeners();
    }
  }

  void _handleWebViewError(WebResourceError error) {
    _crashCount++;

    FirebaseCrashlytics.instance.recordError(
      Exception('WebView Error: ${error.description}'),
      StackTrace.current,
      reason: 'WebView Surface Crash',
      information: [
        'Error Code: ${error.errorCode}',
        'Document Key: $_currentDocumentKey',
        'Crash Count: $_crashCount',
      ],
      fatal: _crashCount > 2,
    );

    if (_crashCount > 2) {
      _hasWebViewCrashed = true;
      _isLoading = false;
      notifyListeners();
    } else {
      _attemptRecovery();
    }
  }

  void _attemptRecovery() {
    log("🔄 Attempting WebView recovery...");
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_isDisposed) return;
      try {
        _webViewHeight = MAX_SURFACE_HEIGHT * 0.5;
        _loadHtmlContent();
        log("✅ WebView recovery initiated");
      } catch (e) {
        log("❌ WebView recovery failed: $e");
        _logCrashlyticsError("Recovery Failed", e, StackTrace.current);
      }
    });
  }

  void _logCrashlyticsError(String context, dynamic error, StackTrace stackTrace) {
    FirebaseCrashlytics.instance.recordError(
      error,
      stackTrace,
      reason: context,
      information: [
        'Document Key: $_currentDocumentKey',
        'HTML Size: ${_currentHtmlText.length}',
      ],
    );
  }

  void _injectHeightCheck() {
    if (_isDisposed) return;

    try {
      _webViewController!.runJavaScript('''
        (function() {
          var maxHeight = $MAX_SURFACE_HEIGHT;
          var minHeight = 100;

          function sendHeight() {
            try {
              var height = Math.max(
                document.body.scrollHeight || minHeight,
                document.documentElement.scrollHeight || minHeight
              );
              
              height = Math.min(height, maxHeight);
              height = Math.max(height, minHeight);
              
              if (window.HeightChannel) {
                window.HeightChannel.postMessage(height.toString());
              }
            } catch(e) {
              if (window.HeightChannel) {
                window.HeightChannel.postMessage(minHeight.toString());
              }
            }
          }

          setTimeout(sendHeight, 50);
          setTimeout(sendHeight, 200);
          setTimeout(sendHeight, 500);
        })();
      ''');
    } catch (e) {
      log("Error injecting height check: $e");
    }
  }

  Future<void> _applyTextDecoration(Color selectedColor, [TextDecorationStyle? underlineStyle]) async {
    if (_isDisposed) return;
    if (_currentSelection.isCollapsed) return;

    final start = _currentSelection.start;
    final end = _currentSelection.end;

    if (start < 0 || end > _plainText.length || start >= end) return;

    try {
      if (_currentTextDecorationType == TextDecorationType.highlight) {
        final colorValue = selectedColor.value;
        final result = await _channel.invokeMethod("applyHighlight", {
          "start": start,
          "end": end,
          "bgColor": colorValue,
          "documentKey": _currentDocumentKey,
        });

        if (_isDisposed) return;
        _setHighlightsFromPlatformResult(result);
        log("✅ Applied highlight: $start-$end");
      } else if (_currentTextDecorationType == TextDecorationType.underline) {
        final colorValue = selectedColor.value;
        final styleValue = _underlineStyleToString(underlineStyle ?? _underlineStyle);

        log("📝 Applying underline: start=$start, end=$end, color=$colorValue, style=$styleValue");

        final result = await _channel.invokeMethod("applyUnderline", {
          "start": start,
          "end": end,
          "color": colorValue,
          "style": styleValue,
          "documentKey": _currentDocumentKey,
        });

        if (_isDisposed) return;
        _setUnderlinesFromPlatformResult(result);
        log("✅ Applied underline: $start-$end, result: ${_underlineRanges.length} ranges");
      }

      _loadHtmlContent();
      _currentSelection = const TextSelection.collapsed(offset: -1);
      notifyListeners();
      _removeContextMenu();
    } catch (e) {
      debugPrint("❌ Error applying text decoration: $e");
      _logCrashlyticsError("Apply Text Decoration Error", e, StackTrace.current);
    }
  }

  Future<void> removeTextDecorationFromSelection() async {
    if (_isDisposed) return;
    if (_currentSelection.isCollapsed) return;

    final start = _currentSelection.start;
    final end = _currentSelection.end;

    if (start < 0 || end > _plainText.length || start >= end) return;

    try {
      String methodName = _currentTextDecorationType == TextDecorationType.highlight ? "removeHighlight" : "removeUnderline";

      final result = await _channel.invokeMethod(methodName, {
        "start": start,
        "end": end,
        "documentKey": _currentDocumentKey,
      });

      if (_isDisposed) return;

      if (_currentTextDecorationType == TextDecorationType.highlight) {
        _setHighlightsFromPlatformResult(result);
      } else {
        _setUnderlinesFromPlatformResult(result);
      }

      _loadHtmlContent();
      _currentSelection = const TextSelection.collapsed(offset: -1);
      notifyListeners();
      _removeContextMenu();
    } catch (e) {
      debugPrint("Error removing text decoration: $e");
      _logCrashlyticsError("Remove Text Decoration Error", e, StackTrace.current);
    }
  }

  String _underlineStyleToString(TextDecorationStyle style) {
    switch (style) {
      case TextDecorationStyle.solid:
        return 'solid';
      case TextDecorationStyle.double:
        return 'double';
      case TextDecorationStyle.dotted:
        return 'dotted';
      case TextDecorationStyle.dashed:
        return 'dashed';
      case TextDecorationStyle.wavy:
        return 'wavy';
    }
  }

  TextDecorationStyle _stringToUnderlineStyle(String style) {
    switch (style.toLowerCase()) {
      case 'double':
        return TextDecorationStyle.double;
      case 'dotted':
        return TextDecorationStyle.dotted;
      case 'dashed':
        return TextDecorationStyle.dashed;
      case 'wavy':
        return TextDecorationStyle.wavy;
      default:
        return TextDecorationStyle.solid;
    }
  }

  void _handleTextSelectionFromJS(String selectedText) {
    if (_isDisposed) return;

    log("========== JS SELECTION ==========");
    log("Selected: '$selectedText'");

    _removeContextMenu();

    if (selectedText.isNotEmpty && selectedText.trim().isNotEmpty) {
      selectedTextStr = selectedText;
      int foundIndex = _plainText.indexOf(selectedText);

      if (foundIndex == -1) {
        final normalized = selectedText.replaceAll(RegExp(r'\s+'), ' ').trim();
        final plainNormalized = _plainText.replaceAll(RegExp(r'\s+'), ' ');
        foundIndex = plainNormalized.indexOf(normalized);
      }

      if (foundIndex != -1) {
        _currentSelection = TextSelection(
          baseOffset: foundIndex,
          extentOffset: foundIndex + selectedText.length,
        );
        log("✅ Selection: ${foundIndex} -> ${foundIndex + selectedText.length}");
        notifyListeners();
      }
    } else {
      _currentSelection = const TextSelection.collapsed(offset: -1);
      notifyListeners();
    }
  }

  String _buildStyledHtml() {
    if (_plainText.isEmpty) return _currentHtmlText;

    try {
      final doc = html_parser.parse(_currentHtmlText);
      final body = doc.body;
      if (body == null) return _currentHtmlText;

      List<TextStyleRange> allRanges = [];

      // Add highlights
      for (var range in _highlightRanges) {
        final start = (range[0] as num).toInt();
        final end = (range[1] as num).toInt();
        final color = Color((range[2] as num).toInt());
        allRanges.add(TextStyleRange(
          start: start,
          end: end,
          backgroundColor: color,
          textColor: _foreground(color),
          hasHighlight: true,
        ));
      }

      // Add underlines
      for (var range in _underlineRanges) {
        final start = (range[0] as num).toInt();
        final end = (range[1] as num).toInt();
        final color = Color((range[2] as num).toInt());
        final styleStr = range.length > 3 ? range[3].toString() : 'solid';
        final style = _stringToUnderlineStyle(styleStr);

        allRanges.add(TextStyleRange(
          start: start,
          end: end,
          underlineColor: color,
          underlineStyle: style,
          hasUnderline: true,
        ));
      }

      log("📊 Applying ${allRanges.length} style ranges (${_highlightRanges.length} highlights, ${_underlineRanges.length} underlines)");

      allRanges.sort((a, b) => a.start.compareTo(b.start));

      Map<int, List<TextStyleRange>> positionStyles = {};
      for (var range in allRanges) {
        for (int i = range.start; i < range.end && i < _plainText.length; i++) {
          positionStyles[i] = positionStyles[i] ?? [];
          positionStyles[i]!.add(range);
        }
      }

      _processStyledNode(doc, body, positionStyles, 0);

      String html = doc.outerHtml;

      return html;
    } catch (e) {
      log("❌ Error building styled HTML: $e");
      _logCrashlyticsError("Build HTML Error", e, StackTrace.current);
      return _currentHtmlText;
    }
  }

  int _processStyledNode(dom.Document doc, dom.Node node, Map<int, List<TextStyleRange>> positionStyles, int textPos) {
    try {
      if (node.nodeType == dom.Node.TEXT_NODE) {
        final text = node.text ?? "";
        if (text.isEmpty) return textPos;

        List<Map<String, dynamic>> segments = [];
        int start = 0;
        List<TextStyleRange>? currentStyles;

        for (int i = 0; i < text.length; i++) {
          final globalPos = textPos + i;
          final styles = positionStyles[globalPos] ?? [];

          if (!_areStylesEqual(styles, currentStyles)) {
            if (start < i) {
              segments.add({'text': text.substring(start, i), 'styles': currentStyles});
            }
            start = i;
            currentStyles = styles.isNotEmpty ? styles : null;
          }
        }

        if (start < text.length) {
          segments.add({'text': text.substring(start), 'styles': currentStyles});
        }

        if (segments.any((s) => s['styles'] != null)) {
          final parent = node.parent;
          if (parent != null) {
            final index = parent.nodes.indexOf(node);

            for (int i = segments.length - 1; i >= 0; i--) {
              final segment = segments[i];
              final styles = segment['styles'] as List<TextStyleRange>?;

              if (styles != null && styles.isNotEmpty) {
                final span = dom.Element.tag('span');
                span.attributes['style'] = _buildStyleString(styles);
                span.attributes['class'] = 'styled-text';
                span.text = segment['text'];
                parent.nodes.insert(index + 1, span);
              } else {
                parent.nodes.insert(index + 1, dom.Text(segment['text']));
              }
            }
            parent.nodes.remove(node);
          }
        }

        return textPos + text.length;
      } else if (node.nodeType == dom.Node.ELEMENT_NODE) {
        final children = node.nodes.toList();
        for (var child in children) {
          textPos = _processStyledNode(doc, child, positionStyles, textPos);
        }
      }

      return textPos;
    } catch (e) {
      log("Error processing node: $e");
      return textPos;
    }
  }

  bool _areStylesEqual(List<TextStyleRange>? a, List<TextStyleRange>? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null) return false;
    if (a.length != b.length) return false;

    for (int i = 0; i < a.length; i++) {
      if (!_isStyleRangeEqual(a[i], b[i])) return false;
    }
    return true;
  }

  bool _isStyleRangeEqual(TextStyleRange a, TextStyleRange b) {
    return a.backgroundColor == b.backgroundColor && a.textColor == b.textColor && a.underlineColor == b.underlineColor && a.underlineStyle == b.underlineStyle;
  }

  String _buildStyleString(List<TextStyleRange> styles) {
    final buffer = StringBuffer();

    Color? backgroundColor;
    Color? textColor;
    Color? underlineColor;
    TextDecorationStyle? underlineStyle;
    bool hasUnderline = false;

    for (var style in styles) {
      if (style.hasHighlight) {
        backgroundColor = style.backgroundColor;
        textColor = style.textColor;
      }
      if (style.hasUnderline) {
        hasUnderline = true;
        underlineColor = style.underlineColor;
        underlineStyle = style.underlineStyle;
      }
    }

    if (backgroundColor != null) {
      buffer.write('background-color: ${_colorToHex(backgroundColor)}; ');
    }

    if (textColor != null) {
      buffer.write('color: ${_colorToHex(textColor)}; ');
    }

    if (hasUnderline && underlineColor != null) {
      final styleStr = _underlineStyleToCss(underlineStyle ?? TextDecorationStyle.solid);
      buffer.write('text-decoration: underline $styleStr ${_colorToHex(underlineColor)}; ');
      buffer.write('text-decoration-thickness: ${_underlineThickness}px; ');
      buffer.write('text-underline-offset: 2px; ');
    }

    return buffer.toString().trim();
  }

  String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).padLeft(8, '0').substring(2)}';
  }

  String _underlineStyleToCss(TextDecorationStyle style) {
    switch (style) {
      case TextDecorationStyle.solid:
        return 'solid';
      case TextDecorationStyle.double:
        return 'double';
      case TextDecorationStyle.dotted:
        return 'dotted';
      case TextDecorationStyle.dashed:
        return 'dashed';
      case TextDecorationStyle.wavy:
        return 'wavy';
    }
  }

  Color _foreground(Color bg) => ThemeData.estimateBrightnessForColor(bg) == Brightness.dark ? Colors.white : Colors.black;

  void _loadHtmlContent() {
    if (_isDisposed || _isContentTooLarge) return;

    try {
      final htmlContent = _buildSafeHtmlContent();
      _webViewController!.loadHtmlString(htmlContent);
      log("✅ HTML content loaded (${htmlContent.length} bytes)");
    } catch (e) {
      log("❌ Error loading HTML: $e");
      _logCrashlyticsError("HTML Load Error", e, StackTrace.current);
      _hasWebViewCrashed = true;
      _isLoading = false;
      notifyListeners();
    }
  }

  String _buildSafeHtmlContent() {
    final styledHtml = _buildStyledHtml();

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <style>
    * {
      margin: 0;
      padding: 0;
      box-sizing: border-box;
    }
    html, body {
      max-height: ${MAX_SURFACE_HEIGHT}px;
      overflow-x: hidden;
      overflow-y: auto;
      -webkit-user-select: text !important;
      user-select: text !important;
      touch-action: pan-y !important;
      width: 100%;
    }
    body {
      font-size: ${_currentTextSize}px !important;
      line-height: ${_currentTextSize * 1.5}px !important;
      text-align: ${_currentTextAlign} !important;
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif !important;
      padding: 12px !important;
      padding-bottom: 50px !important;
      width: 100% !important;
      font-size: ${_currentTextSize}px !important;
    }

    /* FORCE OVERRIDE ALL INLINE STYLES - MORE AGGRESSIVE */
    body * {
      font-size: ${_currentTextSize}px !important;
      line-height: ${_currentTextSize * 1.5}px !important;
      text-align: ${_currentTextAlign} !important;
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif !important;
    }

    /* SPECIFIC ELEMENTS */
    p, div, span, li, td, th, a, strong, em, b, i, u {
      font-size: inherit !important;
      line-height: inherit !important;
    }

    /* RESET ALL FONT-SIZE ATTRIBUTES */
    [style*="font-size"], [font-size], [size] {
      font-size: ${_currentTextSize}px !important;
    }

    img {
      max-width: calc(100vw - 24px) !important;
      width: 100% !important;
      height: auto !important;
      display: block !important;
      margin: 12px 0 !important;
      object-fit: contain !important;
      box-sizing: border-box !important;
    }

    figure, picture {
      max-width: 100% !important;
      width: 100% !important;
      overflow: visible !important;
      margin: 12px 0 !important;
      padding: 0 !important;
      display: block !important;
    }

    div {
      max-width: 100% !important;
      overflow: visible !important;
    }

    p img {
      max-width: calc(100vw - 24px) !important;
      width: 100% !important;
    }

    ul, ol {
      margin: 12px 0;
      padding-left: 30px;
      display: block;
      width: calc(100% - 30px);
    }

    ul li {
      display: list-item;
      list-style-type: disc;
      list-style-position: outside;
      margin: 6px 0;
    }

    ol li {
      display: list-item;
      list-style-type: decimal;
      list-style-position: outside;
      margin: 6px 0;
    }

    ul ul li {
      list-style-type: circle;
    }

    ul ul ul li {
      list-style-type: square;
    }

    li {
      margin-left: 0;
      padding-left: 5px;
    }

    p {
      margin: 8px 0;
      word-wrap: break-word;
      overflow-wrap: break-word;
      max-width: 100%;
    }

    /* TABLE STYLES - Single definition */
    table {
      border-collapse: collapse !important;
      border-spacing: 0 !important;
      width: auto !important;
      max-width: 100% !important;
      display: table !important;
      margin: 8px 0 !important;
      border: 1px solid #000000 !important; /* Border color for table */
    }

    /* Table cells border */
    td, th {
      padding: 6px 8px !important;
      vertical-align: top !important;
      text-align: left !important;
      border: 1px solid #000000 !important; /* Same border color */
    }

    /* Remove extra borders from nested tables */
    table table {
      border: 1px solid #000000 !important; /* Keep border for nested tables */
    }

    table table td, table table th {
      border: 1px solid #000000 !important; /* Same color for nested cells */
    }

    /* Scrollable table wrapper */
    .table-container {
      max-width: 100%;
      overflow-x: auto;
      margin: 8px 0;
    }

    [style*="width"] {
      width: 100% !important;
      max-width: 100% !important;
    }

    ::selection {
      background-color: rgba(0, 123, 255, 0.5) !important;
    }

    /* IMPORTANT: Prevent any font-size reset */
    .font-size-reset-prevention {
      font-size: ${_currentTextSize}px !important;
    }
  </style>
</head>
<body class="font-size-reset-prevention">
  $styledHtml

  <script>
    (function() {
      window.onerror = function(msg, url, lineNo, columnNo, error) {
        if (window.CrashReport) {
          window.CrashReport.postMessage('JS Error: ' + msg);
        }
        return false;
      };

      var maxHeight = $MAX_SURFACE_HEIGHT;
      var minHeight = 100;
      var lastSelection = '';
      var fontSize = ${_currentTextSize};

      // Function to forcefully apply font size to all elements
      function forceApplyFontSize() {
        try {
          // Apply to all elements
          var allElements = document.querySelectorAll('*');
          allElements.forEach(function(el) {
            if (el.style && el.style.fontSize) {
              el.style.fontSize = fontSize + 'px';
            }
            // Also handle font-size attribute
            if (el.hasAttribute('font-size')) {
              el.setAttribute('font-size', fontSize);
            }
            if (el.hasAttribute('size')) {
              el.setAttribute('size', Math.round(fontSize / 2)); // For font tag
            }
          });

          // Apply to body class for extra prevention
          document.body.classList.add('font-size-reset-prevention');
          document.body.style.fontSize = fontSize + 'px';

          console.log('Font size forced to: ' + fontSize + 'px');
        } catch(e) {
          console.warn('Error forcing font size:', e);
        }
      }

      function forceImageFullWidth() {
        var images = document.querySelectorAll('img');
        images.forEach(function(img) {
          img.style.width = '100%';
          img.style.maxWidth = 'calc(100vw - 24px)';
          img.style.height = 'auto';
          img.style.display = 'block';

          var parent = img.parentElement;
          if (parent) {
            parent.style.width = '100%';
            parent.style.maxWidth = '100%';
          }
        });
      }

      function waitForImagesToLoad(callback) {
        forceImageFullWidth();

        var images = document.querySelectorAll('img');
        var loaded = 0;
        var total = images.length;

        if (total === 0) {
          callback();
          return;
        }

        images.forEach(function(img) {
          if (img.complete) {
            loaded++;
            if (loaded === total) {
              forceImageFullWidth();
              callback();
            }
          } else {
            img.addEventListener('load', function() {
              loaded++;
              if (loaded === total) {
                forceImageFullWidth();
                callback();
              }
            });
            img.addEventListener('error', function() {
              loaded++;
              if (loaded === total) callback();
            });
          }
        });
      }

      // Apply font size on DOM ready
      function applyInitialFontSize() {
        setTimeout(function() {
          forceApplyFontSize();
          setTimeout(forceApplyFontSize, 100);
          setTimeout(forceApplyFontSize, 500);
        }, 50);
      }

      document.addEventListener('contextmenu', function(e) {
        try {
          const selection = window.getSelection();
          const hasSelection = selection && selection.toString().trim().length > 0;
          if (!hasSelection) {
            e.preventDefault();
            return false;
          }
          e.preventDefault();
          checkAndSendSelection();
        } catch(err) {
          if (window.CrashReport) {
            window.CrashReport.postMessage('Context menu error: ' + err.message);
          }
        }
      }, { capture: true, passive: false });

      document.addEventListener('touchend', function(e) {
        setTimeout(checkAndSendSelection, 150);
      }, { passive: true });

      document.addEventListener('mouseup', function(e) {
        setTimeout(checkAndSendSelection, 100);
      });

      function checkAndSendSelection() {
        try {
          const selection = window.getSelection();
          const selectedText = selection ? selection.toString().trim() : '';

          if (selectedText !== lastSelection) {
            lastSelection = selectedText;
            if (window.FlutterChannel) {
              window.FlutterChannel.postMessage(selectedText);
            }
          }
        } catch (error) {
          if (window.CrashReport) {
            window.CrashReport.postMessage('Selection error: ' + error.message);
          }
        }
      }

      function sendHeight() {
        try {
          if (!window.HeightChannel) return;

          var body = document.body;
          var docElement = document.documentElement;

          if (!body && !docElement) {
            window.HeightChannel.postMessage(minHeight.toString());
            return;
          }

          var height = minHeight;

          if (body) {
            height = Math.max(
              height,
              body.scrollHeight || minHeight,
              body.offsetHeight || minHeight
            );
          }

          if (docElement) {
            height = Math.max(
              height,
              docElement.scrollHeight || minHeight,
              docElement.offsetHeight || minHeight
            );
          }

          if (height > maxHeight) {
            console.warn('Height capped: ' + height + ' -> ' + maxHeight);
            height = maxHeight;
          }

          if (height < minHeight) {
            height = minHeight;
          }

          window.HeightChannel.postMessage(height.toString());
        } catch (error) {
          if (window.CrashReport) {
            window.CrashReport.postMessage('Height error: ' + error.message);
          }
          if (window.HeightChannel) {
            window.HeightChannel.postMessage(minHeight.toString());
          }
        }
      }

      // Initialize on load
      if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', function() {
          waitForImagesToLoad(function() {
            applyInitialFontSize();
            setTimeout(sendHeight, 50);
            setTimeout(sendHeight, 200);
            setTimeout(sendHeight, 500);
          });
        });
      } else {
        waitForImagesToLoad(function() {
          applyInitialFontSize();
          setTimeout(sendHeight, 50);
          setTimeout(sendHeight, 200);
          setTimeout(sendHeight, 500);
        });
      }

      // Mutation observer to catch any font-size changes
      var observer = new MutationObserver(function(mutations) {
        mutations.forEach(function(mutation) {
          if (mutation.type === 'attributes' &&
              (mutation.attributeName === 'style' ||
               mutation.attributeName === 'font-size' ||
               mutation.attributeName === 'size')) {
            setTimeout(forceApplyFontSize, 10);
          }
        });
      });

      // Start observing
      observer.observe(document.body, {
        attributes: true,
        attributeFilter: ['style', 'font-size', 'size'],
        subtree: true,
        childList: true
      });
    })();
  </script>
</body>
</html>
    ''';
  }

  void _removeContextMenu() {
    if (_overlayEntry != null) {
      _overlayEntry!.remove();
      _overlayEntry = null;
    }
  }

  void showContextMenu(BuildContext context, Offset position, bool isBookSearch) {
    _removeContextMenu();

    final overlay = Overlay.of(context, rootOverlay: true);
    final size = MediaQuery.of(context).size;

    _overlayEntry = OverlayEntry(
      builder: (overlayContext) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _removeContextMenu,
        child: Stack(
          children: [
            Positioned(
              top: position.dy < size.height / 2 ? position.dy + 40 : position.dy - 280,
              left: (size.width - 280) / 2,
              child: GestureDetector(
                onTap: () {},
                child: Material(
                  elevation: 16.0,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 280,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildModeButton(
                              icon: Icons.format_color_fill,
                              label: "Highlight",
                              isSelected: _currentTextDecorationType == TextDecorationType.highlight,
                              onPressed: () => setTextDecorationType(TextDecorationType.highlight),
                            ),
                            _buildModeButton(
                              icon: Icons.format_underlined,
                              label: "Underline",
                              isSelected: _currentTextDecorationType == TextDecorationType.underline,
                              onPressed: () => setTextDecorationType(TextDecorationType.underline),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildActionButton(
                              icon: Icons.auto_fix_off,
                              color: Colors.red.shade400,
                              tooltip: "Remove",
                              onPressed: removeTextDecorationFromSelection,
                            ),
                            _buildActionButton(
                              icon: Icons.copy,
                              color: Colors.blue.shade400,
                              tooltip: "Copy",
                              onPressed: () {
                                if (selectedTextStr != null) {
                                  Clipboard.setData(ClipboardData(text: selectedTextStr!));
                                  _removeContextMenu();
                                }
                              },
                            ),
                            _buildActionButton(
                              icon: Icons.close,
                              color: Colors.grey.shade600,
                              tooltip: "Close",
                              onPressed: _removeContextMenu,
                            ),
                            if (isBookSearch)
                              _buildActionButton(
                                icon: Icons.search,
                                color: Colors.pink.shade600,
                                tooltip: "Search",
                                onPressed: () {
                                  _removeContextMenu();
                                  log("selectedTextStr==> ${selectedTextStr}");
                                  final provider = context.read<GranthaViewModel>();
                                  provider.isShowSearchGranthaHomePage();
                                  provider.searchController.text = selectedTextStr ?? "";
                                  provider.fetchGranthaDataApi(data: {"search": provider.searchController.text});
                                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => HomePage()), (route) => false);
                                },
                              ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12.0),
                          child: Divider(height: 1, thickness: 1),
                        ),
                        Text(
                          _currentTextDecorationType == TextDecorationType.highlight ? "Select Highlight Color" : "Select Underline Style",
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                        if (_currentTextDecorationType == TextDecorationType.highlight)
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            alignment: WrapAlignment.center,
                            children: colors.map((c) {
                              return GestureDetector(
                                onTap: () {
                                  if (selectedTextStr != null) {
                                    _applyTextDecoration(c);
                                  }
                                },
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: c,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                      boxShadow: [
                                      BoxShadow(
                                        color: c.withOpacity(0.5),
                                        blurRadius: 8,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Icon(Icons.format_color_fill, color: _foreground(c), size: 18),
                                ),
                              );
                            }).toList(),
                          )
                        else
                          Column(
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: underlineColors.map((c) {
                                  return GestureDetector(
                                    onTap: () {
                                      if (selectedTextStr != null) {
                                        updateUnderlineSettings(underlineColor: c);
                                        _applyTextDecoration(c, _underlineStyle);
                                      }
                                    },
                                    child: Container(
                                      width: 35,
                                      height: 35,
                                      decoration: BoxDecoration(
                                        color: c,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2),
                                        boxShadow: [
                                          BoxShadow(
                                            color: c.withOpacity(0.5),
                                            blurRadius: 8,
                                            spreadRadius: 2,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: underlineStyles.map((style) {
                                  return GestureDetector(
                                    onTap: () {
                                      if (selectedTextStr != null) {
                                        updateUnderlineSettings(style: style);
                                        _applyTextDecoration(_underlineColor, style);
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: _underlineColor, width: 2),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        _getStyleLabel(style),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: _underlineColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    overlay.insert(_overlayEntry!);
  }

  String _getStyleLabel(TextDecorationStyle style) {
    switch (style) {
      case TextDecorationStyle.solid:
        return "Solid";
      case TextDecorationStyle.dashed:
        return "Dash";
      case TextDecorationStyle.dotted:
        return "Dot";
      case TextDecorationStyle.double:
        return "Double";
      case TextDecorationStyle.wavy:
        return "Wavy";
    }
  }

  Widget _buildModeButton({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade50 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.blue.shade300 : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isSelected ? Colors.blue.shade700 : Colors.grey.shade700, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.blue.shade700 : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
      ),
    );
  }

  void reset() {
    _crashCount = 0;
    _hasWebViewCrashed = false;
    _isLoading = true;
    notifyListeners();
  }

  void cleanAllHighLightAndOther()async{
    await _channel.invokeMethod("clearAllData");
  }

  @override
  void dispose() {
    _isDisposed = true;
    _removeContextMenu();
    FirebaseCrashlytics.instance.log('Provider disposed: $_currentDocumentKey');
    super.dispose();
  }
}

// Support classes
class TextStyleRange {
  final int start;
  final int end;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? underlineColor;
  final TextDecorationStyle? underlineStyle;
  final bool hasHighlight;
  final bool hasUnderline;

  TextStyleRange({
    required this.start,
    required this.end,
    this.backgroundColor,
    this.textColor,
    this.underlineColor,
    this.underlineStyle,
    this.hasHighlight = false,
    this.hasUnderline = false,
  });
}

enum TextDecorationType {
  highlight,
  underline,
}