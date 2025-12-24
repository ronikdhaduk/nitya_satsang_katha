import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'html_highlighter_provider.dart';


class HtmlTextHighlighterStateless extends StatelessWidget {
  final String htmlText;
  final double textSize;
  final TextAlign textAlign;
  final String documentKey;
  final double? height;
  final double maxHeight;
  final bool isBookSearch;

  const HtmlTextHighlighterStateless({
    super.key,
    required this.htmlText,
    this.textSize = 18.0,
    this.textAlign = TextAlign.justify,
    required this.documentKey,
    this.height,
    this.maxHeight = 10000.0,
    this.isBookSearch = true,
  });

  String get _uniqueKey => '$documentKey-${textSize.toStringAsFixed(1)}-${textAlign.name}';

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      key: ValueKey(_uniqueKey),
      create: (context) {
        final provider = HtmlHighlighterProvider();
        // Initialize after first frame
        WidgetsBinding.instance.addPostFrameCallback((_) {
          provider.initialize(
            htmlText: htmlText,
            documentKey: documentKey,
            textSize: textSize,
            textAlign: textAlign,
          );
        });
        return provider;
      },
      builder: (context, child) {
        return Consumer<HtmlHighlighterProvider>(
          builder: (context, provider, child) {
            // Show context menu when text is selected
            if (provider.currentSelection.isValid && !provider.currentSelection.isCollapsed && provider.selectedText != null && provider.selectedText!.isNotEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) {
                  final size = MediaQuery.of(context).size;
                  final position = Offset(size.width / 2, size.height / 3);
                  provider.showContextMenu(context, position, isBookSearch);
                }
              });
            }

            if (provider.isLoading) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (provider.hasWebViewCrashed) {
              return _buildErrorView(context, provider);
            }

            if (provider.isContentTooLarge) {
              return _buildChunkedView(provider);
            }

            return _buildWebView(context, provider);
          },
        );
      },
    );
  }

  Widget _buildErrorView(BuildContext context, HtmlHighlighterProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'Content failed to load',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'This content is too large or complex to display.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                // provider.reset();
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  provider.initialize(
                    htmlText: htmlText,
                    documentKey: documentKey,
                    textSize: textSize,
                    textAlign: textAlign,
                  );
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChunkedView(HtmlHighlighterProvider provider) {
    // You'll need to implement chunked view logic here
    // This is simplified version
    return SizedBox(
      height: height ?? 4000,
      child: Center(
        child: Text(
          'Content too large to display',
          style: TextStyle(fontSize: textSize),
        ),
      ),
    );
  }

  Widget _buildWebView(BuildContext context, HtmlHighlighterProvider provider) {
    final double maxSafeHeight = 15000;
    final double finalHeight = provider.webViewHeight > maxSafeHeight ? maxSafeHeight : provider.webViewHeight;

    return Padding(
      padding: const EdgeInsets.all(2.0),
      child: SizedBox(
        height: height ?? finalHeight,
        child: provider.webViewController != null
            ? WebViewWidget(
          controller: provider.webViewController!,
          gestureRecognizers: {
            Factory<LongPressGestureRecognizer>(() => LongPressGestureRecognizer()),
          },
        )
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}




/// old StatefulWidget ka code

// import 'dart:developer';
// import 'package:firebase_crashlytics/firebase_crashlytics.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:html/dom.dart' as dom;
// import 'package:html/parser.dart' show parse;
// import 'package:url_launcher/url_launcher.dart';
// import 'package:webview_flutter/webview_flutter.dart';
//
// class HtmlTextHighlighter extends StatefulWidget {
//   final String htmlText;
//   final double textSize;
//   final TextAlign textAlign;
//   final String documentKey;
//   final double? height;
//   final double maxHeight;
//
//   const HtmlTextHighlighter({
//     super.key,
//     required this.htmlText,
//     this.textSize = 18.0,
//     this.textAlign = TextAlign.justify,
//     required this.documentKey,
//     this.height,
//     this.maxHeight = 10000.0,
//   });
//
//   @override
//   State<HtmlTextHighlighter> createState() => _HtmlTextHighlighterState();
// }
//
// class _HtmlTextHighlighterState extends State<HtmlTextHighlighter> {
//   static const MethodChannel _channel = MethodChannel("com.example.nitya_satsang_katha/highlight");
//
//   // CRITICAL: Realistic size limits to prevent Chromium crashes
//   // Chromium cannot handle surfaces larger than ~16000px
//   static const double MAX_SURFACE_HEIGHT = 15000.0;
//   static const int MAX_HTML_SIZE = 5000000;
//   static const int MAX_PLAIN_TEXT_SIZE = 5000000;
//
//
//   late WebViewController _webViewController;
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
//
//   List<int> _htmlToPlainTextMap = [];
//   String? selectedTextStr;
//   OverlayEntry? _overlayEntry;
//
//   final List<Color> _colors = [
//     Colors.yellow,
//     Colors.orange,
//     Colors.green,
//     Colors.pink,
//     Colors.blue,
//     Colors.red,
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//     _checkContentSize();
//     if (!_isContentTooLarge) {
//       _initWebViewController();
//       _safeInitialize();
//     }
//   }
//
//   void _checkContentSize() {
//     final htmlSize = widget.htmlText.length;
//
//     FirebaseCrashlytics.instance.setCustomKey('html_size_bytes', htmlSize);
//
//     if (htmlSize > MAX_HTML_SIZE) {
//       log("⚠️ HTML content too large: $htmlSize bytes");
//       FirebaseCrashlytics.instance.log('HTML content too large: $htmlSize bytes');
//
//       setState(() {
//         _isContentTooLarge = true;
//         _isLoading = false;
//       });
//     }
//   }
//
//   void _safeInitialize() {
//     try {
//       final doc = parse(widget.htmlText);
//       _plainText = _extractPlainTextWithMapping(doc);
//
//       if (_plainText.length > MAX_PLAIN_TEXT_SIZE) {
//         log("⚠️ Plain text too large: ${_plainText.length} chars");
//         FirebaseCrashlytics.instance.log('Plain text too large: ${_plainText.length} chars');
//
//         setState(() {
//           _isContentTooLarge = true;
//           _isLoading = false;
//         });
//         return;
//       }
//
//       _initializeHighlights();
//     } catch (e) {
//       log("Error in initialization: $e");
//       _logCrashlyticsError("Initialization Error", e, StackTrace.current);
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }
//
//   void _initWebViewController() {
//     _webViewController = WebViewController()
//       ..setJavaScriptMode(JavaScriptMode.unrestricted)
//       ..setBackgroundColor(Colors.transparent)
//       ..addJavaScriptChannel(
//         'FlutterChannel',
//         onMessageReceived: (JavaScriptMessage message) {
//           if (_isDisposed || !mounted) return;
//           _handleTextSelectionFromJS(message.message);
//         },
//       )
//       ..addJavaScriptChannel(
//         'HeightChannel',
//         onMessageReceived: (JavaScriptMessage message) {
//           if (_isDisposed || !mounted) return;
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
//     //  // browser or specific app in open link
//       ..setNavigationDelegate(
//         NavigationDelegate(
//           onNavigationRequest: (NavigationRequest request) {
//             // Allow initial HTML loading
//             if (request.url.startsWith('data:text/html')) {
//               return NavigationDecision.navigate;
//             }
//
//             // Block navigation for any other URL (links)
//             // and open them externally instead
//             if (request.url.startsWith('http://') || request.url.startsWith('https://')) {
//               _launchURL(request.url);
//               return NavigationDecision.prevent;
//             }
//
//             return NavigationDecision.navigate;
//           },
//           onPageFinished: (String url) {
//             if (_isDisposed || !mounted) return;
//             _injectHeightCheck();
//             if (mounted) {
//               setState(() {
//                 _isInitialized = true;
//                 _hasWebViewCrashed = false;
//               });
//             }
//           },
//           onWebResourceError: (WebResourceError error) {
//             log("⚠️ WebView Resource Error: ${error.description}");
//             _handleWebViewError(error);
//           },
//         ),
//       );
//
//       //  // app in open link
//
//       // ..setNavigationDelegate(
//       //   NavigationDelegate(
//       //     onPageFinished: (String url) {
//       //       if (_isDisposed || !mounted) return;
//       //       _injectHeightCheck();
//       //       if (mounted) {
//       //         setState(() {
//       //           _isInitialized = true;
//       //           _hasWebViewCrashed = false;
//       //         });
//       //       }
//       //     },
//       //     onWebResourceError: (WebResourceError error) {
//       //       log("⚠️ WebView Resource Error: ${error.description}");
//       //       _handleWebViewError(error);
//       //     },
//       //   ),
//       // );
//   }
//
//   void _handleHeightUpdate(String heightString) {
//     if (_isDisposed || !mounted) return;
//
//     try {
//       double newHeight = double.tryParse(heightString) ?? 0.0;
//       _requestedHeight = newHeight;
//
//       // If JS reported the cap value, treat as 'too large' and don't use as actual surface height.
//       final bool jsCapped = (newHeight >= MAX_SURFACE_HEIGHT - 1);
//
//       // CRITICAL: enforce an even smaller safe limit for actual surface
//       const double SAFE_RENDER_HEIGHT = 5000.0; // each webview page size - adjust if you want
//       const double HARD_CAP = 15000.0; // keep in sync with your MAX_SURFACE_HEIGHT constant
//
//       if (newHeight > HARD_CAP) {
//         newHeight = HARD_CAP;
//       }
//
//       // If JS capped (meaning content too tall) we don't set the WebView to that height.
//       if (jsCapped) {
//         log("⚠️ JS reported capped height. Switching to fallback mode.");
//         // mark content as large so the UI can switch to a chunked renderer
//         setState(() {
//           _isContentTooLarge = true;
//           _isLoading = false;
//         });
//         // don't update the webview height to the very large value
//         return;
//       }
//
//       // If it's a normal (safe) height, but keep it bounded by SAFE_RENDER_HEIGHT to be extra safe.
//       final double finalHeight = newHeight.clamp(100.0, SAFE_RENDER_HEIGHT);
//
//       if ((finalHeight - _webViewHeight).abs() > 1) {
//         setState(() {
//           _webViewHeight = finalHeight;
//         });
//         log("📏 WebView height updated (safe): $_webViewHeight (requested: $_requestedHeight)");
//       }
//     } catch (e) {
//       log("Error parsing height: $e");
//       _logCrashlyticsError("Height Parse Error", e, StackTrace.current);
//       if (mounted) {
//         setState(() {
//           _webViewHeight = 500.0;
//         });
//       }
//     }
//   }
//
// // Splits HTML into roughly equal chunks by text length.
// // For better UX try splitting by paragraphs or <p> tags.
//   List<String> _splitHighlightedHtmlIntoChunks(String highlightedHtml, {int approxCharsPerChunk = 30000}) {
//     final List<String> chunks = [];
//     int offset = 0;
//     final int total = highlightedHtml.length;
//     while (offset < total) {
//       final int end = (offset + approxCharsPerChunk) > total ? total : (offset + approxCharsPerChunk);
//       // try to split on a close paragraph end if possible
//       int splitPoint = highlightedHtml.lastIndexOf('</p>', end);
//       if (splitPoint <= offset)
//         splitPoint = end;
//       else
//         splitPoint += 4; // include </p>
//       chunks.add(highlightedHtml.substring(offset, splitPoint));
//       offset = splitPoint;
//     }
//     return chunks;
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
//         'Document Key: ${widget.documentKey}',
//         'Crash Count: $_crashCount',
//         'HTML Size: ${widget.htmlText.length}',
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
//       if (mounted) {
//         setState(() {
//           _hasWebViewCrashed = true;
//           _isLoading = false;
//         });
//       }
//     } else {
//       _attemptRecovery();
//     }
//   }
//
//   void _attemptRecovery() {
//     log("🔄 Attempting WebView recovery...");
//
//     Future.delayed(const Duration(milliseconds: 500), () {
//       if (_isDisposed || !mounted) return;
//
//       try {
//         // Reduce height significantly for recovery
//         _webViewHeight = MAX_SURFACE_HEIGHT * 0.5; // Use 50% of max for safety
//         log("Reducing height for recovery: $_webViewHeight");
//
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
//         'Document Key: ${widget.documentKey}',
//         'HTML Size: ${widget.htmlText.length}',
//         'Text Size: ${widget.textSize}',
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
//   Future<void> _launchURL(String url) async {
//     try {
//       final Uri uri = Uri.parse(url);
//
//       // Try to launch the URL
//       if (await canLaunchUrl(uri)) {
//         await launchUrl(
//           uri,
//           mode: LaunchMode.externalApplication, // Opens in external browser
//           // OR use LaunchMode.inAppWebView for in-app browser
//         );
//       } else {
//         log("Could not launch $url");
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('Could not open link: $url')),
//           );
//         }
//       }
//     } catch (e) {
//       log("Error launching URL: $e");
//       _logCrashlyticsError("URL Launch Error", e, StackTrace.current);
//     }
//   }
//
//   void _injectHeightCheck() {
//     if (_isDisposed) return;
//
//     try {
//       _webViewController.runJavaScript('''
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
//                 // Default to minimum height if elements are null
//                 if (!body && !docElement) {
//                   console.warn('Document body and documentElement are null');
//                   window.HeightChannel.postMessage(minHeight.toString());
//                   return;
//                 }
//                
//                 var height = minHeight;
//                
//                 // Safely calculate height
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
//                 // CRITICAL: Cap at max height
//                 if (height > maxHeight) {
//                   console.warn('Height exceeds max: ' + height + ', capping at ' + maxHeight);
//                   height = maxHeight;
//                 }
//                
//                 // Ensure minimum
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
//                 // Send safe default
//                 if (window.HeightChannel) {
//                   window.HeightChannel.postMessage(minHeight.toString());
//                 }
//               }
//             }
//            
//             // Wait for DOM to be ready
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
//             // Monitor for dynamic changes with null check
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
//
//       if (mounted) {
//         setState(() {
//           _webViewHeight = 500.0; // Safe fallback
//         });
//       }
//     }
//   }
//
//   @override
//   void didUpdateWidget(HtmlTextHighlighter oldWidget) {
//     super.didUpdateWidget(oldWidget);
//
//     if (oldWidget.documentKey != widget.documentKey) {
//       _crashCount = 0;
//       _checkContentSize();
//       if (!_isContentTooLarge) {
//         _initializeHighlights();
//       }
//     }
//
//     if (oldWidget.htmlText != widget.htmlText || oldWidget.textSize != widget.textSize || oldWidget.textAlign != widget.textAlign) {
//       _checkContentSize();
//
//       if (!_isContentTooLarge) {
//         setState(() {
//           _webViewHeight = 100.0;
//           _requestedHeight = 100.0;
//           _isInitialized = false;
//           _hasWebViewCrashed = false;
//
//           if (oldWidget.htmlText != widget.htmlText) {
//             try {
//               final doc = parse(widget.htmlText);
//               _plainText = _extractPlainTextWithMapping(doc);
//               _initializeHighlights();
//             } catch (e) {
//               log("Error updating HTML: $e");
//               _logCrashlyticsError("HTML Update Error", e, StackTrace.current);
//             }
//           }
//         });
//
//         _loadHtmlContent();
//       }
//     }
//   }
//
//   String _extractPlainTextWithMapping(dom.Document doc) {
//     final body = doc.body;
//     if (body == null) return "";
//
//     StringBuffer plainText = StringBuffer();
//     _htmlToPlainTextMap = [];
//
//     void traverseNodes(dom.Node node) {
//       try {
//         if (node.nodeType == dom.Node.TEXT_NODE) {
//           final text = node.text ?? "";
//           final startPos = plainText.length;
//
//           for (int i = 0; i < text.length; i++) {
//             plainText.write(text[i]);
//             _htmlToPlainTextMap.add(startPos + i);
//           }
//         } else if (node.nodeType == dom.Node.ELEMENT_NODE) {
//           for (var child in node.nodes) {
//             traverseNodes(child);
//           }
//         }
//       } catch (e) {
//         log("Error traversing nodes: $e");
//         _logCrashlyticsError("Node Traverse Error", e, StackTrace.current);
//       }
//     }
//
//     traverseNodes(body);
//     return plainText.toString();
//   }
//
//   Future<void> _initializeHighlights() async {
//     if (_isDisposed || !mounted || _isContentTooLarge) return;
//
//     setState(() {
//       _isLoading = true;
//     });
//
//     try {
//       await _channel.invokeMethod("setDocumentKey", {
//         "documentKey": widget.documentKey,
//       });
//
//       final result = await _channel.invokeMethod("getHighlights", {
//         "documentKey": widget.documentKey,
//       });
//
//       if (!mounted || _isDisposed) return;
//
//       _setHighlightsFromPlatformResult(result);
//       _loadHtmlContent();
//     } catch (e) {
//       debugPrint("Failed to initialize highlights: $e");
//       _logCrashlyticsError("Highlight Init Error", e, StackTrace.current);
//       if (mounted && !_isDisposed) {
//         _loadHtmlContent();
//       }
//     } finally {
//       if (mounted && !_isDisposed) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }
//
//   void _setHighlightsFromPlatformResult(dynamic result) {
//     if (_isDisposed || !mounted) return;
//
//     if (result == null) {
//       setState(() {
//         _highlightRanges = [];
//       });
//       return;
//     }
//
//     try {
//       final List<List<int>> parsed = (result as List).map<List<int>>((e) {
//         final list = List<int>.from(e.map((x) => (x as num).toInt()));
//         return list;
//       }).toList();
//
//       setState(() {
//         _highlightRanges = parsed;
//       });
//     } catch (ex) {
//       debugPrint("Failed parsing highlights result: $ex");
//       _logCrashlyticsError("Highlight Parse Error", ex, StackTrace.current);
//       setState(() {
//         _highlightRanges = [];
//       });
//     }
//   }
//
//   Future<void> _applyHighlightWithColor(Color selectedColor) async {
//     if (_isDisposed || !mounted) return;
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
//         "documentKey": widget.documentKey,
//       });
//
//       if (_isDisposed || !mounted) return;
//
//       _setHighlightsFromPlatformResult(result);
//       _loadHtmlContent();
//
//       setState(() {
//         _currentSelection = const TextSelection.collapsed(offset: -1);
//       });
//
//       _removeContextMenu();
//     } catch (e) {
//       debugPrint("Error applying highlight: $e");
//       _logCrashlyticsError("Apply Highlight Error", e, StackTrace.current);
//     }
//   }
//
//   Future<void> _removeHighlightFromSelection() async {
//     if (_isDisposed || !mounted) return;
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
//         "documentKey": widget.documentKey,
//       });
//
//       if (_isDisposed || !mounted) return;
//
//       _setHighlightsFromPlatformResult(result);
//       _loadHtmlContent();
//
//       setState(() {
//         _currentSelection = const TextSelection.collapsed(offset: -1);
//       });
//
//       _removeContextMenu();
//     } catch (e) {
//       debugPrint("Error removing highlight: $e");
//       _logCrashlyticsError("Remove Highlight Error", e, StackTrace.current);
//     }
//   }
//
//   Color _foreground(Color bg) => ThemeData.estimateBrightnessForColor(bg) == Brightness.dark ? Colors.white : Colors.black;
//
//   String _buildHighlightedHtml() {
//     if (_plainText.isEmpty || _highlightRanges.isEmpty) {
//       return widget.htmlText;
//     }
//
//     try {
//       final doc = parse(widget.htmlText);
//       final body = doc.body;
//       if (body == null) return widget.htmlText;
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
//       return widget.htmlText;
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
//   void _loadHtmlContent() {
//     if (_isDisposed || _isContentTooLarge) return;
//
//     try {
//       final htmlContent = _buildSafeHtmlContent();
//       _webViewController.loadHtmlString(htmlContent);
//
//       FirebaseCrashlytics.instance.setCustomKey('last_load_timestamp', DateTime.now().toIso8601String());
//       FirebaseCrashlytics.instance.setCustomKey('html_content_size', htmlContent.length);
//     } catch (e) {
//       log("Error loading HTML content: $e");
//       _logCrashlyticsError("HTML Load Error", e, StackTrace.current);
//
//       if (mounted) {
//         setState(() {
//           _hasWebViewCrashed = true;
//           _isLoading = false;
//         });
//       }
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
//       font-size: ${widget.textSize}px;
//       line-height: ${widget.textSize * 1.5}px;
//       text-align: ${_convertAlign(widget.textAlign)};
//       font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
//       padding: 12px;
//       padding-bottom: 50px;
//       width: 100%;
//     }
//    
//     /* Image styles - FULL WIDTH DISPLAY */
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
//     /* Image container styles */
//     figure, picture {
//       max-width: 100% !important;
//       width: 100% !important;
//       overflow: visible !important;
//       margin: 12px 0 !important;
//       padding: 0 !important;
//       display: block !important;
//     }
//    
//     /* Div containing images */
//     div {
//       max-width: 100% !important;
//       overflow: visible !important;
//     }
//    
//     /* Paragraph with images */
//     p img {
//       max-width: calc(100vw - 24px) !important;
//       width: 100% !important;
//     }
//    
//     /* List styles */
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
//     /* Paragraph spacing */
//     p {
//       margin: 8px 0;
//       word-wrap: break-word;
//       overflow-wrap: break-word;
//       max-width: 100%;
//     }
//    
//     /* Table styles */
//     table {
//       max-width: 100%;
//       width: 100%;
//       overflow-x: auto;
//       display: block;
//     }
//    
//     /* Remove any inline width restrictions */
//     [style*="width"] {
//       width: 100% !important;
//       max-width: 100% !important;
//     }
//    
//     ::selection {
//       background-color: rgba(0, 123, 255, 0.5) !important;
//     }
//   </style>
// </head>
// <body>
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
//
//       // Force all images to full width
//       function forceImageFullWidth() {
//         var images = document.querySelectorAll('img');
//         images.forEach(function(img) {
//           img.style.width = '100%';
//           img.style.maxWidth = 'calc(100vw - 24px)';
//           img.style.height = 'auto';
//           img.style.display = 'block';
//          
//           // Remove any parent container width restrictions
//           var parent = img.parentElement;
//           if (parent) {
//             parent.style.width = '100%';
//             parent.style.maxWidth = '100%';
//           }
//         });
//       }
//
//       // Ensure all images are loaded before calculating height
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
//       if (document.readyState === 'loading') {
//         document.addEventListener('DOMContentLoaded', function() {
//           waitForImagesToLoad(function() {
//             setTimeout(sendHeight, 50);
//             setTimeout(sendHeight, 200);
//             setTimeout(sendHeight, 500);
//           });
//         });
//       } else {
//         waitForImagesToLoad(function() {
//           setTimeout(sendHeight, 50);
//           setTimeout(sendHeight, 200);
//           setTimeout(sendHeight, 500);
//         });
//       }
//     })();
//   </script>
// </body>
// </html>
//     ''';
//   }
//
//   void _showContextMenu(BuildContext context, Offset position) {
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
//                                   ScaffoldMessenger.of(context).showSnackBar(
//                                     const SnackBar(
//                                       content: Text('Copied to clipboard'),
//                                       duration: Duration(seconds: 1),
//                                     ),
//                                   );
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
//                             for (final c in _colors)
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
//   void _handleTextSelectionFromJS(String selectedText) {
//     if (_isDisposed || !mounted) return;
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
//         if (mounted && start >= 0 && end <= _plainText.length) {
//           setState(() {
//             _currentSelection = TextSelection(
//               baseOffset: start,
//               extentOffset: end,
//             );
//           });
//
//           log("✅ Found selection at: $start -> $end");
//
//           Future.delayed(const Duration(milliseconds: 200), () {
//             if (_isDisposed || !mounted) return;
//             if (_currentSelection.isValid && !_currentSelection.isCollapsed) {
//               final size = MediaQuery.of(context).size;
//               final position = Offset(size.width / 2, size.height / 3);
//               _showContextMenu(context, position);
//             }
//           });
//         }
//       }
//     } else {
//       if (mounted) {
//         setState(() {
//           _currentSelection = const TextSelection.collapsed(offset: -1);
//         });
//       }
//     }
//   }
//
//   String _convertAlign(TextAlign align) {
//     switch (align) {
//       case TextAlign.center:
//         return "center";
//       case TextAlign.left:
//         return "left";
//       case TextAlign.justify:
//         return "justify";
//       default:
//         return "justify";
//     }
//   }
//
//   String _wrapChunkInDoc(String chunkHtml) {
//     return '''
// <!DOCTYPE html>
// <html>
// <head>
//   <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
//   <style>
//     * { margin:0; padding:0; box-sizing:border-box; }
//     html, body { 
//       overflow-y:auto; 
//       overflow-x: hidden;
//       -webkit-user-select:text; 
//       user-select:text; 
//       font-family:-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
//       touch-action: pan-y !important;
//     }
//     body { 
//       font-size: ${widget.textSize}px; 
//       line-height: ${widget.textSize * 1.5}px; 
//       text-align: ${_convertAlign(widget.textAlign)}; 
//       padding: 8px;
//       padding-bottom: 50px;
//     }
//    
//     /* Image styles - IMPORTANT for complete image display */
//     img {
//       max-width: 100% !important;
//       height: auto !important;
//       width: auto !important;
//       display: block;
//       margin: 12px auto;
//       object-fit: contain;
//     }
//    
//     /* Ensure image containers don't crop */
//     figure, picture, div {
//       overflow: visible !important;
//       max-width: 100%;
//     }
//    
//     /* List styles */
//     ul, ol {
//       margin: 12px 0;
//       padding-left: 30px;
//       display: block;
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
//     p {
//       margin: 8px 0;
//       word-wrap: break-word;
//       overflow-wrap: break-word;
//     }
//    
//     ::selection { background-color: rgba(0,123,255,0.4); }
//   </style>
// </head>
// <body>
//   $chunkHtml
//   <script>
//     (function() {
//       function waitForImagesToLoad(callback) {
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
//             if (loaded === total) callback();
//           } else {
//             img.addEventListener('load', function() {
//               loaded++;
//               if (loaded === total) callback();
//             });
//             img.addEventListener('error', function() {
//               loaded++;
//               if (loaded === total) callback();
//             });
//           }
//         });
//       }
//      
//       document.addEventListener('mouseup', function() {
//         try {
//           const s = window.getSelection();
//           if (s && s.toString().trim().length) {
//             if (window.FlutterChannel) window.FlutterChannel.postMessage(s.toString());
//           }
//         } catch (e) {}
//       });
//      
//       // Recalculate height after images load
//       waitForImagesToLoad(function() {
//         if (window.HeightChannel) {
//           var height = Math.max(
//             document.body.scrollHeight,
//             document.documentElement.scrollHeight
//           );
//           window.HeightChannel.postMessage(height.toString());
//         }
//       });
//     })();
//   </script>
// </body>
// </html>
// ''';
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_isLoading) {
//       return const Center(
//         child: Padding(
//           padding: EdgeInsets.all(20.0),
//           child: CircularProgressIndicator(),
//         ),
//       );
//     }
//
//     if (_hasWebViewCrashed) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Icon(Icons.error_outline, size: 64, color: Colors.red),
//               const SizedBox(height: 16),
//               const Text(
//                 'Content failed to load',
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 8),
//               const Text(
//                 'This content is too large or complex to display.',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(color: Colors.grey),
//               ),
//               const SizedBox(height: 16),
//               ElevatedButton.icon(
//                 onPressed: () {
//                   setState(() {
//                     _hasWebViewCrashed = false;
//                     _crashCount = 0;
//                     _isLoading = true;
//                   });
//                   _initializeHighlights();
//                 },
//                 icon: const Icon(Icons.refresh),
//                 label: const Text('Retry'),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//
//     if (_isContentTooLarge) {
//       // Use chunked WebViews OR HtmlWidget fallback. We'll try chunked WebViews first:
//       final highlightedHtml = _buildHighlightedHtml();
//       final pages = _splitHighlightedHtmlIntoChunks(highlightedHtml, approxCharsPerChunk: 25000);
//
//       // safe page height - should be well below chromium limit
//       final double pageHeight = (widget.height ?? 4000.0).clamp(400.0, 6000.0);
//
//       return SizedBox(
//         height: pageHeight,
//         child: PageView.builder(
//           itemCount: pages.length,
//           itemBuilder: (context, index) {
//             final controller = WebViewController()
//               ..setJavaScriptMode(JavaScriptMode.unrestricted)
//               ..setBackgroundColor(Colors.transparent)
//               ..addJavaScriptChannel('FlutterChannel', onMessageReceived: (msg) {
//                 if (_isDisposed) return;
//                 _handleTextSelectionFromJS(msg.message);
//               })
//               ..loadHtmlString(_wrapChunkInDoc(pages[index]));
//
//             return WebViewWidget(
//               controller: controller,
//               gestureRecognizers: {
//                 Factory<LongPressGestureRecognizer>(() => LongPressGestureRecognizer()),
//               },
//             );
//           },
//         ),
//       );
//     }
//     double maxSafeHeight = 15000;
//
//     double finalHeight = _webViewHeight > maxSafeHeight ? maxSafeHeight : _webViewHeight;
//
//     return Padding(
//       padding: const EdgeInsets.all(12.0),
//       child: SizedBox(
//         height: widget.height ?? finalHeight,
//         child: WebViewWidget(
//           controller: _webViewController,
//           gestureRecognizers: {
//             Factory<LongPressGestureRecognizer>(() => LongPressGestureRecognizer()),
//           },
//         ),
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _isDisposed = true;
//     _removeContextMenu();
//
//     FirebaseCrashlytics.instance.log('Widget disposed: ${widget.documentKey}');
//     FirebaseCrashlytics.instance.setCustomKey('final_crash_count', _crashCount);
//
//     debugPrint("Disposing HtmlTextHighlighter for ${widget.documentKey}");
//     super.dispose();
//   }
// }