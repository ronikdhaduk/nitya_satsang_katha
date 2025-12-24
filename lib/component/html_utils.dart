import 'dart:ui';

import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' show parse;
import 'dart:developer';

class HtmlUtils {

  static String extractPlainTextWithMapping(String html, List<int> htmlToPlainTextMap) {
    final doc = parse(html);
    final body = doc.body;
    if (body == null) return "";

    StringBuffer plainText = StringBuffer();
    htmlToPlainTextMap.clear();

    void traverseNodes(dom.Node node) {
      try {
        if (node.nodeType == dom.Node.TEXT_NODE) {
          final text = node.text ?? "";
          final startPos = plainText.length;

          for (int i = 0; i < text.length; i++) {
            plainText.write(text[i]);
            htmlToPlainTextMap.add(startPos + i);
          }
        } else if (node.nodeType == dom.Node.ELEMENT_NODE) {
          for (var child in node.nodes) {
            traverseNodes(child);
          }
        }
      } catch (e) {
        log("Error traversing nodes: $e");
      }
    }

    traverseNodes(body);
    return plainText.toString();
  }

  static String convertTextAlignToString(TextAlign align) {
    switch (align) {
      case TextAlign.center:
        return "center";
      case TextAlign.left:
        return "left";
      case TextAlign.right:
        return "right";
      case TextAlign.justify:
        return "justify";
      default:
        return "justify";
    }
  }
}