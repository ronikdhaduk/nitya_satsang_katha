// class HtmlHighlighterProvider extends ChangeNotifier {
//   static const MethodChannel _channel = MethodChannel("com.example.nitya_satsang_katha/highlight");
//
//   static const double MAX_SURFACE_HEIGHT = 15000.0;
//   static const int MAX_HTML_SIZE = 5000000;
//   static const int MAX_PLAIN_TEXT_SIZE = 5000000;
//
//   WebViewController? _webViewController;
//   String _plainText = "";
//   List<List<int>> _highlightRanges = [];
//   TextSelection _currentSelection = const TextSelection.collapsed(offset: -1);
//   bool _isLoading = true;
//   bool _isDisposed = false;
//   bool _isInitialized = false;
//   bool _hasWebViewCrashed = false;
//   bool _isContentTooLarge = false;
//   int _crashCount = 0;
//   double _webViewHeight = 100.0;
//   double _requestedHeight = 100.0;
//   List<int> _htmlToPlainTextMap = [];
//   String? selectedTextStr;
//   OverlayEntry? _overlayEntry;
//
//   // Parameters from widget
//   String _currentHtmlText = "";
//   String _currentDocumentKey = "";
//   double _currentTextSize = 18.0;
//   String _currentTextAlign = "justify";
//
//   // Getters
//   WebViewController? get webViewController => _webViewController;
//
//   bool get isLoading => _isLoading;
//
//   bool get hasWebViewCrashed => _hasWebViewCrashed;
//
//   bool get isContentTooLarge => _isContentTooLarge;
//
//   bool get isInitialized => _isInitialized;
//
//   double get webViewHeight => _webViewHeight;
//
//   TextSelection get currentSelection => _currentSelection;
//
//   String? get selectedText => selectedTextStr;
//
//   List<List<int>> get highlightRanges => _highlightRanges;
//
//   int get crashCount => _crashCount;
//
//   final List<Color> colors = [
//     Colors.yellow,
//     Colors.orange,
//     Colors.green,
//     Colors.pink,
//     Colors.blue,
//     Colors.red,
//   ];
//
//   void updateTextSize(double newSize) {
//     if (_isDisposed) return;
//
//     _currentTextSize = newSize;
//
//     if (!_isContentTooLarge && !_hasWebViewCrashed) {
//       _loadHtmlContent();
//     }
//
//     notifyListeners();
//   }
//
//   void updateTextAlign(TextAlign newAlign) {
//     if (_isDisposed) return;
//
//     _currentTextAlign = HtmlUtils.convertTextAlignToString(newAlign);
//
//     if (!_isContentTooLarge && !_hasWebViewCrashed) {
//       _loadHtmlContent();
//     }
//
//     notifyListeners();
//   }
//
//   // Initialize with widget parameters
//   Future<void> initialize({
//     required String htmlText,
//     required String documentKey,
//     required double textSize,
//     required TextAlign textAlign,
//   }) async {
//     _currentHtmlText = htmlText;
//     _currentDocumentKey = documentKey;
//     _currentTextSize = textSize;
//     _currentTextAlign = HtmlUtils.convertTextAlignToString(textAlign);
//
//     // Check content size
//     _checkContentSize();
//
//     if (!_isContentTooLarge) {
//       await _initWebViewController();
//       await _safeInitialize();
//     }
//   }
//
//   void _checkContentSize() {
//     final htmlSize = _currentHtmlText.length;
//     FirebaseCrashlytics.instance.setCustomKey('html_size_bytes', htmlSize);
//
//     if (htmlSize > MAX_HTML_SIZE) {
//       log("⚠️ HTML content too large: $htmlSize bytes");
//       FirebaseCrashlytics.instance.log('HTML content too large: $htmlSize bytes');
//
//       _isContentTooLarge = true;
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   Future<void> _initWebViewController() async {
//     _webViewController = WebViewController()
//       ..setJavaScriptMode(JavaScriptMode.unrestricted)
//       ..setBackgroundColor(Colors.transparent)
//       ..addJavaScriptChannel(
//         'FlutterChannel',
//         onMessageReceived: (JavaScriptMessage message) {
//           if (_isDisposed) return;
//           _handleTextSelectionFromJS(message.message);
//         },
//       )
//       ..addJavaScriptChannel(
//         'HeightChannel',
//         onMessageReceived: (JavaScriptMessage message) {
//           if (_isDisposed) return;
//           _handleHeightUpdate(message.message);
//         },
//       )
//       ..addJavaScriptChannel(
//         'DebugChannel',
//         onMessageReceived: (JavaScriptMessage message) {
//           log(" DEBUG: ${message.message}");
//         },
//       )
//       ..addJavaScriptChannel(
//         'CrashReport',
//         onMessageReceived: (JavaScriptMessage message) {
//           _logCrashlyticsError("JavaScript Error", Exception(message.message), StackTrace.current);
//         },
//       )
//       ..setNavigationDelegate(
//         NavigationDelegate(
//           onNavigationRequest: (NavigationRequest request) {
//             if (request.url.startsWith('data:text/html')) {
//               return NavigationDecision.navigate;
//             }
//             if (request.url.startsWith('http://') || request.url.startsWith('https://')) {
//               // URL launch will be handled by widget
//               return NavigationDecision.prevent;
//             }
//             return NavigationDecision.navigate;
//           },
//           onPageFinished: (String url) {
//             if (_isDisposed) return;
//             _injectHeightCheck();
//             _isInitialized = true;
//             _hasWebViewCrashed = false;
//             notifyListeners();
//           },
//           onWebResourceError: (WebResourceError error) {
//             log("⚠️ WebView Resource Error: ${error.description}");
//             _handleWebViewError(error);
//           },
//         ),
//       );
//   }
//
//   Future<void> _safeInitialize() async {
//     try {
//       _plainText = HtmlUtils.extractPlainTextWithMapping(_currentHtmlText, _htmlToPlainTextMap);
//
//       if (_plainText.length > MAX_PLAIN_TEXT_SIZE) {
//         log("⚠️ Plain text too large: ${_plainText.length} chars");
//         FirebaseCrashlytics.instance.log('Plain text too large: ${_plainText.length} chars');
//
//         _isContentTooLarge = true;
//         _isLoading = false;
//         notifyListeners();
//         return;
//       }
//
//       await _initializeHighlights();
//     } catch (e) {
//       log("Error in initialization: $e");
//       _logCrashlyticsError("Initialization Error", e, StackTrace.current);
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   Future<void> _initializeHighlights() async {
//     if (_isDisposed || _isContentTooLarge) return;
//
//     _isLoading = true;
//     notifyListeners();
//
//     try {
//       await _channel.invokeMethod("setDocumentKey", {
//         "documentKey": _currentDocumentKey,
//       });
//
//       final result = await _channel.invokeMethod("getHighlights", {
//         "documentKey": _currentDocumentKey,
//       });
//
//       if (_isDisposed) return;
//
//       _setHighlightsFromPlatformResult(result);
//       _loadHtmlContent();
//     } catch (e) {
//       debugPrint("Failed to initialize highlights: $e");
//       _logCrashlyticsError("Highlight Init Error", e, StackTrace.current);
//       if (!_isDisposed) {
//         _loadHtmlContent();
//       }
//     } finally {
//       if (!_isDisposed) {
//         _isLoading = false;
//         notifyListeners();
//       }
//     }
//   }
//
//   void _setHighlightsFromPlatformResult(dynamic result) {
//     if (_isDisposed) return;
//
//     if (result == null) {
//       _highlightRanges = [];
//       notifyListeners();
//       return;
//     }
//
//     try {
//       final List<List<int>> parsed = (result as List).map<List<int>>((e) {
//         final list = List<int>.from(e.map((x) => (x as num).toInt()));
//         return list;
//       }).toList();
//
//       _highlightRanges = parsed;
//       notifyListeners();
//     } catch (ex) {
//       debugPrint("Failed parsing highlights result: $ex");
//       _logCrashlyticsError("Highlight Parse Error", ex, StackTrace.current);
//       _highlightRanges = [];
//       notifyListeners();
//     }
//   }
//
//   void _handleHeightUpdate(String heightString) {
//     if (_isDisposed) return;
//
//     try {
//       double newHeight = double.tryParse(heightString) ?? 0.0;
//       _requestedHeight = newHeight;
//
//       final bool jsCapped = (newHeight >= MAX_SURFACE_HEIGHT - 1);
//       const double SAFE_RENDER_HEIGHT = 5000.0;
//       const double HARD_CAP = 15000.0;
//
//       if (newHeight > HARD_CAP) {
//         newHeight = HARD_CAP;
//       }
//
//       if (jsCapped) {
//         log("⚠️ JS reported capped height. Switching to fallback mode.");
//         _isContentTooLarge = true;
//         _isLoading = false;
//         notifyListeners();
//         return;
//       }
//
//       final double finalHeight = newHeight.clamp(100.0, SAFE_RENDER_HEIGHT);
//
//       if ((finalHeight - _webViewHeight).abs() > 1) {
//         _webViewHeight = finalHeight;
//         notifyListeners();
//         log("📏 WebView height updated (safe): $_webViewHeight (requested: $_requestedHeight)");
//       }
//     } catch (e) {
//       log("Error parsing height: $e");
//       _logCrashlyticsError("Height Parse Error", e, StackTrace.current);
//       _webViewHeight = 500.0;
//       notifyListeners();
//     }
//   }
//
//   void _handleWebViewError(WebResourceError error) {
//     _crashCount++;
//
//     FirebaseCrashlytics.instance.recordError(
//       Exception('WebView Error: ${error.description}'),
//       StackTrace.current,
//       reason: 'WebView Surface Crash',
//       information: [
//         'Error Code: ${error.errorCode}',
//         'Error Type: ${error.errorType}',
//         'Document Key: $_currentDocumentKey',
//         'Crash Count: $_crashCount',
//         'HTML Size: ${_currentHtmlText.length}',
//         'Requested Height: $_requestedHeight',
//         'Actual Height: $_webViewHeight',
//         'Max Height: $MAX_SURFACE_HEIGHT',
//         'Is Content Too Large: $_isContentTooLarge',
//       ],
//       fatal: _crashCount > 2,
//     );
//
//     FirebaseCrashlytics.instance.setCustomKey('webview_crash_count', _crashCount);
//     FirebaseCrashlytics.instance.setCustomKey('surface_height', _webViewHeight.toInt());
//     FirebaseCrashlytics.instance.setCustomKey('requested_surface_height', _requestedHeight.toInt());
//
//     if (_crashCount > 2) {
//       _hasWebViewCrashed = true;
//       _isLoading = false;
//       notifyListeners();
//     } else {
//       _attemptRecovery();
//     }
//   }
//
//   void _attemptRecovery() {
//     log("🔄 Attempting WebView recovery...");
//
//     Future.delayed(const Duration(milliseconds: 500), () {
//       if (_isDisposed) return;
//
//       try {
//         _webViewHeight = MAX_SURFACE_HEIGHT * 0.5;
//         log("Reducing height for recovery: $_webViewHeight");
//         _loadHtmlContent();
//         log("✅ WebView recovery initiated");
//       } catch (e) {
//         log("❌ WebView recovery failed: $e");
//         _logCrashlyticsError("Recovery Failed", e, StackTrace.current);
//       }
//     });
//   }
//
//   void _logCrashlyticsError(String context, dynamic error, StackTrace stackTrace) {
//     FirebaseCrashlytics.instance.recordError(
//       error,
//       stackTrace,
//       reason: context,
//       information: [
//         'Document Key: $_currentDocumentKey',
//         'HTML Size: ${_currentHtmlText.length}',
//         'Text Size: $_currentTextSize',
//         'WebView Height: $_webViewHeight',
//         'Requested Height: $_requestedHeight',
//         'Max Surface Height: $MAX_SURFACE_HEIGHT',
//         'Is Disposed: $_isDisposed',
//         'Crash Count: $_crashCount',
//       ],
//     );
//
//     FirebaseCrashlytics.instance.setCustomKey('last_error_context', context);
//     FirebaseCrashlytics.instance.setCustomKey('error_timestamp', DateTime.now().toIso8601String());
//   }
//
//   void _injectHeightCheck() {
//     if (_isDisposed) return;
//
//     try {
//       _webViewController!.runJavaScript('''
//         (function() {
//           try {
//             var maxHeight = $MAX_SURFACE_HEIGHT;
//             var minHeight = 100;
//
//             function sendHeight() {
//               try {
//                 if (!window.HeightChannel) {
//                   console.warn('HeightChannel not available');
//                   return;
//                 }
//
//                 var body = document.body;
//                 var docElement = document.documentElement;
//
//                 if (!body && !docElement) {
//                   console.warn('Document body and documentElement are null');
//                   window.HeightChannel.postMessage(minHeight.toString());
//                   return;
//                 }
//
//                 var height = minHeight;
//
//                 if (body) {
//                   height = Math.max(
//                     height,
//                     body.scrollHeight || minHeight,
//                     body.offsetHeight || minHeight
//                   );
//                 }
//
//                 if (docElement) {
//                   height = Math.max(
//                     height,
//                     docElement.scrollHeight || minHeight,
//                     docElement.offsetHeight || minHeight
//                   );
//                 }
//
//                 if (height > maxHeight) {
//                   console.warn('Height exceeds max: ' + height + ', capping at ' + maxHeight);
//                   height = maxHeight;
//                 }
//
//                 if (height < minHeight) {
//                   height = minHeight;
//                 }
//
//                 window.HeightChannel.postMessage(height.toString());
//               } catch(e) {
//                 console.error('Height send error:', e);
//                 if (window.CrashReport) {
//                   window.CrashReport.postMessage('Height calculation error: ' + e.message);
//                 }
//                 if (window.HeightChannel) {
//                   window.HeightChannel.postMessage(minHeight.toString());
//                 }
//               }
//             }
//
//             if (document.readyState === 'loading') {
//               document.addEventListener('DOMContentLoaded', function() {
//                 setTimeout(sendHeight, 50);
//                 setTimeout(sendHeight, 200);
//               });
//             } else {
//               setTimeout(sendHeight, 50);
//               setTimeout(sendHeight, 200);
//             }
//
//             if (document.body) {
//               var observer = new MutationObserver(function(mutations) {
//                 setTimeout(sendHeight, 150);
//               });
//
//               observer.observe(document.body, {
//                 childList: true,
//                 subtree: true,
//                 attributes: true
//               });
//             }
//
//           } catch(e) {
//             console.error('Height check injection error:', e);
//             if (window.CrashReport) {
//               window.CrashReport.postMessage('Height check error: ' + e.message);
//             }
//             if (window.HeightChannel) {
//               window.HeightChannel.postMessage('100');
//             }
//           }
//         })();
//       ''');
//     } catch (e) {
//       log("Error injecting height check: $e");
//       _logCrashlyticsError("Height Injection Error", e, StackTrace.current);
//       _webViewHeight = 500.0;
//       notifyListeners();
//     }
//   }
//
//   Future<void> _applyHighlightWithColor(Color selectedColor) async {
//     if (_isDisposed) return;
//
//     if (_currentSelection.isCollapsed) return;
//
//     final start = _currentSelection.start;
//     final end = _currentSelection.end;
//     final colorValue = selectedColor.value;
//
//     if (start < 0 || end > _plainText.length || start >= end) return;
//
//     try {
//       final result = await _channel.invokeMethod("applyHighlight", {
//         "start": start,
//         "end": end,
//         "bgColor": colorValue,
//         "documentKey": _currentDocumentKey,
//       });
//
//       if (_isDisposed) return;
//
//       _setHighlightsFromPlatformResult(result);
//       _loadHtmlContent();
//
//       _currentSelection = const TextSelection.collapsed(offset: -1);
//       notifyListeners();
//
//       _removeContextMenu();
//     } catch (e) {
//       debugPrint("Error applying highlight: $e");
//       _logCrashlyticsError("Apply Highlight Error", e, StackTrace.current);
//     }
//   }
//
//   Future<void> _removeHighlightFromSelection() async {
//     if (_isDisposed) return;
//
//     if (_currentSelection.isCollapsed) return;
//
//     final start = _currentSelection.start;
//     final end = _currentSelection.end;
//
//     if (start < 0 || end > _plainText.length || start >= end) return;
//
//     try {
//       final result = await _channel.invokeMethod("removeHighlight", {
//         "start": start,
//         "end": end,
//         "documentKey": _currentDocumentKey,
//       });
//
//       if (_isDisposed) return;
//
//       _setHighlightsFromPlatformResult(result);
//       _loadHtmlContent();
//
//       _currentSelection = const TextSelection.collapsed(offset: -1);
//       notifyListeners();
//
//       _removeContextMenu();
//     } catch (e) {
//       debugPrint("Error removing highlight: $e");
//       _logCrashlyticsError("Remove Highlight Error", e, StackTrace.current);
//     }
//   }
//
//   void _handleTextSelectionFromJS(String selectedText) {
//     if (_isDisposed) return;
//
//     log("========== JS SELECTION CHANGED ==========");
//     log("Selected text: '$selectedText'");
//     log("==========================================");
//
//     _removeContextMenu();
//
//     if (selectedText.isNotEmpty && selectedText.trim().isNotEmpty) {
//       selectedTextStr = selectedText;
//
//       int foundIndex = _plainText.indexOf(selectedText);
//
//       if (foundIndex == -1) {
//         final normalizedSelected = selectedText.replaceAll(RegExp(r'\s+'), ' ').trim();
//         final normalizedPlain = _plainText.replaceAll(RegExp(r'\s+'), ' ');
//         foundIndex = normalizedPlain.indexOf(normalizedSelected);
//
//         if (foundIndex != -1) {
//           int originalPos = 0;
//           int normalizedPos = 0;
//
//           while (normalizedPos < foundIndex && originalPos < _plainText.length) {
//             if (!RegExp(r'\s').hasMatch(_plainText[originalPos])) {
//               normalizedPos++;
//             } else if (normalizedPos < foundIndex) {
//               normalizedPos++;
//             }
//             originalPos++;
//           }
//           foundIndex = originalPos;
//         }
//       }
//
//       if (foundIndex != -1) {
//         final start = foundIndex;
//         final end = start + selectedText.length;
//
//         if (start >= 0 && end <= _plainText.length) {
//           _currentSelection = TextSelection(
//             baseOffset: start,
//             extentOffset: end,
//           );
//
//           log("✅ Found selection at: $start -> $end");
//           notifyListeners();
//         }
//       }
//     } else {
//       _currentSelection = const TextSelection.collapsed(offset: -1);
//       notifyListeners();
//     }
//   }
//
//   String _buildHighlightedHtml() {
//     if (_plainText.isEmpty || _highlightRanges.isEmpty) {
//       return _currentHtmlText;
//     }
//
//     try {
//       final doc = parse(_currentHtmlText);
//       final body = doc.body;
//       if (body == null) return _currentHtmlText;
//
//       final sortedRanges = List<List<int>>.from(_highlightRanges);
//       sortedRanges.sort((a, b) => a[0].compareTo(b[0]));
//
//       Map<int, Color> highlightMap = {};
//       for (var range in sortedRanges) {
//         final start = range[0];
//         final end = range[1];
//         final color = Color(range[2]);
//         for (int i = start; i < end && i < _plainText.length; i++) {
//           highlightMap[i] = color;
//         }
//       }
//
//       _processNode(doc, body, highlightMap, 0);
//
//       String html = doc.outerHtml;
//       html = html.replaceAll(
//         RegExp(r'font-feature-settings\s*:\s*[^;"]*;?', caseSensitive: false),
//         '',
//       );
//
//       return html;
//     } catch (e) {
//       log("Error building highlighted HTML: $e");
//       _logCrashlyticsError("Build HTML Error", e, StackTrace.current);
//       return _currentHtmlText;
//     }
//   }
//
//   int _processNode(dom.Document doc, dom.Node node, Map<int, Color> highlightMap, int textPos) {
//     try {
//       if (node.nodeType == dom.Node.TEXT_NODE) {
//         final text = node.text ?? "";
//         if (text.isEmpty) return textPos;
//
//         List<Map<String, dynamic>> segments = [];
//         int start = 0;
//         Color? currentColor;
//
//         for (int i = 0; i < text.length; i++) {
//           final globalPos = textPos + i;
//           final color = highlightMap[globalPos];
//
//           if (color != currentColor) {
//             if (start < i) {
//               segments.add({
//                 'text': text.substring(start, i),
//                 'color': currentColor,
//               });
//             }
//             start = i;
//             currentColor = color;
//           }
//         }
//
//         if (start < text.length) {
//           segments.add({
//             'text': text.substring(start),
//             'color': currentColor,
//           });
//         }
//
//         if (segments.any((s) => s['color'] != null)) {
//           final parent = node.parent;
//           if (parent != null) {
//             final index = parent.nodes.indexOf(node);
//
//             for (int i = segments.length - 1; i >= 0; i--) {
//               final segment = segments[i];
//               if (segment['color'] != null) {
//                 final color = segment['color'] as Color;
//                 final span = dom.Element.tag('span');
//                 final hexColor = '#${color.value.toRadixString(16).padLeft(8, '0').substring(2)}';
//                 final textColor = _foreground(color) == Colors.white ? '#ffffff' : '#000000';
//                 span.attributes['style'] = 'background-color: $hexColor; color: $textColor;';
//                 span.text = segment['text'];
//                 parent.nodes.insert(index + 1, span);
//               } else {
//                 parent.nodes.insert(index + 1, dom.Text(segment['text']));
//               }
//             }
//
//             parent.nodes.remove(node);
//           }
//         }
//
//         return textPos + text.length;
//       } else if (node.nodeType == dom.Node.ELEMENT_NODE) {
//         final children = node.nodes.toList();
//         for (var child in children) {
//           textPos = _processNode(doc, child, highlightMap, textPos);
//         }
//       }
//
//       return textPos;
//     } catch (e) {
//       log("Error processing node: $e");
//       return textPos;
//     }
//   }
//
//   Color _foreground(Color bg) => ThemeData.estimateBrightnessForColor(bg) == Brightness.dark ? Colors.white : Colors.black;
//
//   void _loadHtmlContent() {
//     if (_isDisposed || _isContentTooLarge) return;
//
//     try {
//       final htmlContent = _buildSafeHtmlContent();
//       _webViewController!.loadHtmlString(htmlContent);
//
//       FirebaseCrashlytics.instance.setCustomKey('last_load_timestamp', DateTime.now().toIso8601String());
//       FirebaseCrashlytics.instance.setCustomKey('html_content_size', htmlContent.length);
//     } catch (e) {
//       log("Error loading HTML content: $e");
//       _logCrashlyticsError("HTML Load Error", e, StackTrace.current);
//
//       _hasWebViewCrashed = true;
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   String _buildSafeHtmlContent() {
//     final highlightedHtml = _buildHighlightedHtml();
//
//     return '''
// <!DOCTYPE html>
// <html>
// <head>
//   <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
//   <style>
//     * {
//       margin: 0;
//       padding: 0;
//       box-sizing: border-box;
//     }
//     html, body {
//       max-height: ${MAX_SURFACE_HEIGHT}px;
//       overflow-x: hidden;
//       overflow-y: auto;
//       -webkit-user-select: text !important;
//       user-select: text !important;
//       touch-action: pan-y !important;
//       width: 100%;
//     }
//     body {
//       font-size: ${_currentTextSize}px !important;
//       line-height: ${_currentTextSize * 1.5}px !important;
//       text-align: ${_currentTextAlign} !important;
//       font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif !important;
//       padding: 12px !important;
//       padding-bottom: 50px !important;
//       width: 100% !important;
//       font-size: ${_currentTextSize}px !important;
//     }
//
//     /* FORCE OVERRIDE ALL INLINE STYLES - MORE AGGRESSIVE */
//     body * {
//       font-size: ${_currentTextSize}px !important;
//       line-height: ${_currentTextSize * 1.5}px !important;
//       text-align: ${_currentTextAlign} !important;
//       font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif !important;
//     }
//
//     /* SPECIFIC ELEMENTS */
//     p, div, span, li, td, th, a, strong, em, b, i, u {
//       font-size: inherit !important;
//       line-height: inherit !important;
//     }
//
//     /* RESET ALL FONT-SIZE ATTRIBUTES */
//     [style*="font-size"], [font-size], [size] {
//       font-size: ${_currentTextSize}px !important;
//     }
//
//     img {
//       max-width: calc(100vw - 24px) !important;
//       width: 100% !important;
//       height: auto !important;
//       display: block !important;
//       margin: 12px 0 !important;
//       object-fit: contain !important;
//       box-sizing: border-box !important;
//     }
//
//     figure, picture {
//       max-width: 100% !important;
//       width: 100% !important;
//       overflow: visible !important;
//       margin: 12px 0 !important;
//       padding: 0 !important;
//       display: block !important;
//     }
//
//     div {
//       max-width: 100% !important;
//       overflow: visible !important;
//     }
//
//     p img {
//       max-width: calc(100vw - 24px) !important;
//       width: 100% !important;
//     }
//
//     ul, ol {
//       margin: 12px 0;
//       padding-left: 30px;
//       display: block;
//       width: calc(100% - 30px);
//     }
//
//     ul li {
//       display: list-item;
//       list-style-type: disc;
//       list-style-position: outside;
//       margin: 6px 0;
//     }
//
//     ol li {
//       display: list-item;
//       list-style-type: decimal;
//       list-style-position: outside;
//       margin: 6px 0;
//     }
//
//     ul ul li {
//       list-style-type: circle;
//     }
//
//     ul ul ul li {
//       list-style-type: square;
//     }
//
//     li {
//       margin-left: 0;
//       padding-left: 5px;
//     }
//
//     p {
//       margin: 8px 0;
//       word-wrap: break-word;
//       overflow-wrap: break-word;
//       max-width: 100%;
//     }
//
//     /* TABLE STYLES - Single definition */
//     table {
//       border-collapse: collapse !important;
//       border-spacing: 0 !important;
//       width: auto !important;
//       max-width: 100% !important;
//       display: table !important;
//       margin: 8px 0 !important;
//       border: 1px solid #000000 !important; /* Border color for table */
//     }
//
//     /* Table cells border */
//     td, th {
//       padding: 6px 8px !important;
//       vertical-align: top !important;
//       text-align: left !important;
//       border: 1px solid #000000 !important; /* Same border color */
//     }
//
//     /* Remove extra borders from nested tables */
//     table table {
//       border: 1px solid #000000 !important; /* Keep border for nested tables */
//     }
//
//     table table td, table table th {
//       border: 1px solid #000000 !important; /* Same color for nested cells */
//     }
//
//     /* Scrollable table wrapper */
//     .table-container {
//       max-width: 100%;
//       overflow-x: auto;
//       margin: 8px 0;
//     }
//
//     [style*="width"] {
//       width: 100% !important;
//       max-width: 100% !important;
//     }
//
//     ::selection {
//       background-color: rgba(0, 123, 255, 0.5) !important;
//     }
//
//     /* IMPORTANT: Prevent any font-size reset */
//     .font-size-reset-prevention {
//       font-size: ${_currentTextSize}px !important;
//     }
//   </style>
// </head>
// <body class="font-size-reset-prevention">
//   $highlightedHtml
//
//   <script>
//     (function() {
//       window.onerror = function(msg, url, lineNo, columnNo, error) {
//         if (window.CrashReport) {
//           window.CrashReport.postMessage('JS Error: ' + msg);
//         }
//         return false;
//       };
//
//       var maxHeight = $MAX_SURFACE_HEIGHT;
//       var minHeight = 100;
//       var lastSelection = '';
//       var fontSize = ${_currentTextSize};
//
//       // Function to forcefully apply font size to all elements
//       function forceApplyFontSize() {
//         try {
//           // Apply to all elements
//           var allElements = document.querySelectorAll('*');
//           allElements.forEach(function(el) {
//             if (el.style && el.style.fontSize) {
//               el.style.fontSize = fontSize + 'px';
//             }
//             // Also handle font-size attribute
//             if (el.hasAttribute('font-size')) {
//               el.setAttribute('font-size', fontSize);
//             }
//             if (el.hasAttribute('size')) {
//               el.setAttribute('size', Math.round(fontSize / 2)); // For font tag
//             }
//           });
//
//           // Apply to body class for extra prevention
//           document.body.classList.add('font-size-reset-prevention');
//           document.body.style.fontSize = fontSize + 'px';
//
//           console.log('Font size forced to: ' + fontSize + 'px');
//         } catch(e) {
//           console.warn('Error forcing font size:', e);
//         }
//       }
//
//       function forceImageFullWidth() {
//         var images = document.querySelectorAll('img');
//         images.forEach(function(img) {
//           img.style.width = '100%';
//           img.style.maxWidth = 'calc(100vw - 24px)';
//           img.style.height = 'auto';
//           img.style.display = 'block';
//
//           var parent = img.parentElement;
//           if (parent) {
//             parent.style.width = '100%';
//             parent.style.maxWidth = '100%';
//           }
//         });
//       }
//
//       function waitForImagesToLoad(callback) {
//         forceImageFullWidth();
//
//         var images = document.querySelectorAll('img');
//         var loaded = 0;
//         var total = images.length;
//
//         if (total === 0) {
//           callback();
//           return;
//         }
//
//         images.forEach(function(img) {
//           if (img.complete) {
//             loaded++;
//             if (loaded === total) {
//               forceImageFullWidth();
//               callback();
//             }
//           } else {
//             img.addEventListener('load', function() {
//               loaded++;
//               if (loaded === total) {
//                 forceImageFullWidth();
//                 callback();
//               }
//             });
//             img.addEventListener('error', function() {
//               loaded++;
//               if (loaded === total) callback();
//             });
//           }
//         });
//       }
//
//       // Apply font size on DOM ready
//       function applyInitialFontSize() {
//         setTimeout(function() {
//           forceApplyFontSize();
//           setTimeout(forceApplyFontSize, 100);
//           setTimeout(forceApplyFontSize, 500);
//         }, 50);
//       }
//
//       document.addEventListener('contextmenu', function(e) {
//         try {
//           const selection = window.getSelection();
//           const hasSelection = selection && selection.toString().trim().length > 0;
//           if (!hasSelection) {
//             e.preventDefault();
//             return false;
//           }
//           e.preventDefault();
//           checkAndSendSelection();
//         } catch(err) {
//           if (window.CrashReport) {
//             window.CrashReport.postMessage('Context menu error: ' + err.message);
//           }
//         }
//       }, { capture: true, passive: false });
//
//       document.addEventListener('touchend', function(e) {
//         setTimeout(checkAndSendSelection, 150);
//       }, { passive: true });
//
//       document.addEventListener('mouseup', function(e) {
//         setTimeout(checkAndSendSelection, 100);
//       });
//
//       function checkAndSendSelection() {
//         try {
//           const selection = window.getSelection();
//           const selectedText = selection ? selection.toString().trim() : '';
//
//           if (selectedText !== lastSelection) {
//             lastSelection = selectedText;
//             if (window.FlutterChannel) {
//               window.FlutterChannel.postMessage(selectedText);
//             }
//           }
//         } catch (error) {
//           if (window.CrashReport) {
//             window.CrashReport.postMessage('Selection error: ' + error.message);
//           }
//         }
//       }
//
//       function sendHeight() {
//         try {
//           if (!window.HeightChannel) return;
//
//           var body = document.body;
//           var docElement = document.documentElement;
//
//           if (!body && !docElement) {
//             window.HeightChannel.postMessage(minHeight.toString());
//             return;
//           }
//
//           var height = minHeight;
//
//           if (body) {
//             height = Math.max(
//               height,
//               body.scrollHeight || minHeight,
//               body.offsetHeight || minHeight
//             );
//           }
//
//           if (docElement) {
//             height = Math.max(
//               height,
//               docElement.scrollHeight || minHeight,
//               docElement.offsetHeight || minHeight
//             );
//           }
//
//           if (height > maxHeight) {
//             console.warn('Height capped: ' + height + ' -> ' + maxHeight);
//             height = maxHeight;
//           }
//
//           if (height < minHeight) {
//             height = minHeight;
//           }
//
//           window.HeightChannel.postMessage(height.toString());
//         } catch (error) {
//           if (window.CrashReport) {
//             window.CrashReport.postMessage('Height error: ' + error.message);
//           }
//           if (window.HeightChannel) {
//             window.HeightChannel.postMessage(minHeight.toString());
//           }
//         }
//       }
//
//       // Initialize on load
//       if (document.readyState === 'loading') {
//         document.addEventListener('DOMContentLoaded', function() {
//           waitForImagesToLoad(function() {
//             applyInitialFontSize();
//             setTimeout(sendHeight, 50);
//             setTimeout(sendHeight, 200);
//             setTimeout(sendHeight, 500);
//           });
//         });
//       } else {
//         waitForImagesToLoad(function() {
//           applyInitialFontSize();
//           setTimeout(sendHeight, 50);
//           setTimeout(sendHeight, 200);
//           setTimeout(sendHeight, 500);
//         });
//       }
//
//       // Mutation observer to catch any font-size changes
//       var observer = new MutationObserver(function(mutations) {
//         mutations.forEach(function(mutation) {
//           if (mutation.type === 'attributes' &&
//               (mutation.attributeName === 'style' ||
//                mutation.attributeName === 'font-size' ||
//                mutation.attributeName === 'size')) {
//             setTimeout(forceApplyFontSize, 10);
//           }
//         });
//       });
//
//       // Start observing
//       observer.observe(document.body, {
//         attributes: true,
//         attributeFilter: ['style', 'font-size', 'size'],
//         subtree: true,
//         childList: true
//       });
//     })();
//   </script>
// </body>
// </html>
//     ''';
//   }
//
//   void showContextMenu(BuildContext context, Offset position, bool isBookSearch) {
//     _removeContextMenu();
//
//     final overlay = Overlay.of(context, rootOverlay: true);
//     final size = MediaQuery.of(context).size;
//
//     _overlayEntry = OverlayEntry(
//       builder: (overlayContext) => GestureDetector(
//         behavior: HitTestBehavior.translucent,
//         onTap: _removeContextMenu,
//         child: Stack(
//           children: [
//             Positioned(
//               top: position.dy < size.height / 2 ? position.dy + 40 : position.dy - 220,
//               left: (size.width - 250) / 2,
//               child: GestureDetector(
//                 onTap: () {},
//                 child: Material(
//                   elevation: 16.0,
//                   borderRadius: BorderRadius.circular(16),
//                   shadowColor: Colors.black.withOpacity(0.3),
//                   child: Container(
//                     width: 250,
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(16),
//                       border: Border.all(color: Colors.grey.shade300, width: 1),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.15),
//                           blurRadius: 20,
//                           spreadRadius: 5,
//                           offset: const Offset(0, 10),
//                         ),
//                       ],
//                     ),
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                           children: [
//                             _buildActionButton(
//                               icon: Icons.auto_fix_off,
//                               color: Colors.red.shade400,
//                               tooltip: "Remove Highlight",
//                               onPressed: _removeHighlightFromSelection,
//                             ),
//                             _buildActionButton(
//                               icon: Icons.copy,
//                               color: Colors.blue.shade400,
//                               tooltip: "Copy",
//                               onPressed: () {
//                                 if (selectedTextStr != null) {
//                                   Clipboard.setData(ClipboardData(text: selectedTextStr!));
//                                   _removeContextMenu();
//                                 }
//                               },
//                             ),
//                             _buildActionButton(
//                               icon: Icons.close,
//                               color: Colors.grey.shade600,
//                               tooltip: "Close",
//                               onPressed: _removeContextMenu,
//                             ),
//                             isBookSearch
//                                 ? _buildActionButton(
//                                     icon: Icons.search,
//                                     color: Colors.pink.shade600,
//                                     tooltip: "Search",
//                                     onPressed: () {
//                                       _removeContextMenu();
//                                       log("selectedTextStr==> ${selectedTextStr}");
//                                       final provider = context.read<GranthaViewModel>();
//                                       provider.isShowSearchGranthaHomePage();
//                                       provider.searchController.text = selectedTextStr ?? "";
//                                       provider.fetchGranthaDataApi(data: {"search": provider.searchController.text});
//                                       Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => HomePage()), (route) => false);
//                                     },
//                                   )
//                                 : SizedBox.shrink(),
//                           ],
//                         ),
//                         const Padding(
//                           padding: EdgeInsets.symmetric(vertical: 12.0),
//                           child: Divider(height: 1, thickness: 1),
//                         ),
//                         const Text(
//                           "Select Highlight Color",
//                           style: TextStyle(
//                             fontSize: 13,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.black87,
//                           ),
//                         ),
//                         const SizedBox(height: 12),
//                         Wrap(
//                           spacing: 12,
//                           runSpacing: 12,
//                           alignment: WrapAlignment.center,
//                           children: [
//                             for (final c in colors)
//                               GestureDetector(
//                                 onTap: () {
//                                   if (selectedTextStr != null) {
//                                     _applyHighlightWithColor(c);
//                                   }
//                                 },
//                                 child: Container(
//                                   width: 45,
//                                   height: 45,
//                                   decoration: BoxDecoration(
//                                     color: c,
//                                     shape: BoxShape.circle,
//                                     border: Border.all(
//                                       color: Colors.white,
//                                       width: 3,
//                                     ),
//                                     boxShadow: [
//                                       BoxShadow(
//                                         color: c.withOpacity(0.5),
//                                         blurRadius: 8,
//                                         spreadRadius: 2,
//                                       ),
//                                     ],
//                                   ),
//                                   child: Center(
//                                     child: Icon(
//                                       Icons.format_color_fill,
//                                       color: _foreground(c),
//                                       size: 20,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//
//     overlay.insert(_overlayEntry!);
//     log("Context menu opened at position: $position");
//   }
//
//   Widget _buildActionButton({
//     required IconData icon,
//     required Color color,
//     required String tooltip,
//     required VoidCallback onPressed,
//   }) {
//     return Tooltip(
//       message: tooltip,
//       child: InkWell(
//         onTap: onPressed,
//         borderRadius: BorderRadius.circular(12),
//         child: Container(
//           padding: const EdgeInsets.all(10),
//           decoration: BoxDecoration(
//             color: color.withOpacity(0.1),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Icon(icon, color: color, size: 24),
//         ),
//       ),
//     );
//   }
//
//   void _removeContextMenu() {
//     _overlayEntry?.remove();
//     _overlayEntry = null;
//   }
//
//   void reset() {
//     _crashCount = 0;
//     _hasWebViewCrashed = false;
//     _isLoading = true;
//     notifyListeners();
//   }
//
//   @override
//   void dispose() {
//     _isDisposed = true;
//     _removeContextMenu();
//     FirebaseCrashlytics.instance.log('Provider disposed: $_currentDocumentKey');
//     FirebaseCrashlytics.instance.setCustomKey('final_crash_count', _crashCount);
//     super.dispose();
//   }
// }