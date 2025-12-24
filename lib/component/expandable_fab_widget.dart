import 'package:flutter/material.dart';
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import '../utils/app_color_const.dart';
import '../utils/utils.dart';

class ReusableExpandableFab extends StatelessWidget {
  final double fontSize;
  final TextAlign textAlign;
  final Function(double) onFontSizeChanged;
  final Function(TextAlign) textAlignChanged;

  const ReusableExpandableFab({
    super.key,
    required this.fontSize,
    required this.textAlign,
    required this.onFontSizeChanged,
    required this.textAlignChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ExpandableFab(
      distance: 80,
      type: ExpandableFabType.up,
      pos: ExpandableFabPos.values[0],
      childrenAnimation: ExpandableFabAnimation.rotate,
      openButtonBuilder: RotateFloatingActionButtonBuilder(
        child: const Icon(Icons.add, size: 28),
        fabSize: ExpandableFabSize.regular,
        foregroundColor: Colors.white,
        backgroundColor: AppColorConst.primaryColor,
        shape: const CircleBorder(),
      ),
      closeButtonBuilder: DefaultFloatingActionButtonBuilder(
        child: const Icon(Icons.close, size: 20),
        fabSize: ExpandableFabSize.small,
        foregroundColor: Colors.black,
        backgroundColor: Colors.white,
        shape: const CircleBorder(),
      ),
      children: [
        FloatingActionButton(
          heroTag: "fab4",
          shape: const CircleBorder(),
          backgroundColor: AppColorConst.primaryColor,
          foregroundColor: Colors.white,
          child: const Icon(Icons.format_align_center),
          onPressed: () {
            _showTextAlignDialog(context);
          },
        ),
        FloatingActionButton(
          heroTag: "fab5",
          shape: const CircleBorder(),
          backgroundColor: AppColorConst.primaryColor,
          foregroundColor: Colors.white,
          child: const Icon(Icons.text_fields),
          onPressed: () {
            _showFontSizeDialog(context);
          },
        ),
      ],
    );
  }

  void _showFontSizeDialog(BuildContext context) {
    double tempFontSize = fontSize;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Font Size', style: TextStyle(fontSize: fontSize)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Sample Text',
                    style: TextStyle(fontSize: tempFontSize),
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 40,
                        child: Text('${tempFontSize.toInt()}',
                            style: TextStyle(fontSize: tempFontSize)),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Slider(
                          value: tempFontSize,
                          min: 16.0,
                          max: 30.0,
                          divisions: 20,
                          activeColor: AppColorConst.primaryColor,
                          label: tempFontSize.toInt().toString(),
                          onChanged: (value) {
                            setDialogState(() {
                              tempFontSize = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Cancel', style: TextStyle(color: AppColorConst.primaryColor),),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColorConst.primaryColor
                        ),
                        onPressed: () {
                          onFontSizeChanged(tempFontSize);
                          Navigator.pop(context);
                        },
                        child: Text('Apply', style: TextStyle(color: Colors.white),),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showTextAlignDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Text Alignment'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildAlignOption(context, Icons.format_align_left, TextAlign.left, 'Left'),
              _buildAlignOption(context, Icons.format_align_center, TextAlign.center, 'Center'),
              // _buildAlignOption(context, Icons.format_align_right, TextAlign.right, 'Right'),
              _buildAlignOption(context, Icons.format_align_justify, TextAlign.justify, 'Justify'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlignOption(BuildContext context, IconData icon, TextAlign align, String label) {
    return ListTile(
      leading: Icon(icon,
          color: textAlign == align ? AppColorConst.primaryColor : Colors.grey),
      title: Text(label,
          style: TextStyle(
              color: textAlign == align ? AppColorConst.primaryColor : Colors.black)),
      onTap: () {
        textAlignChanged(align);
        Navigator.pop(context);
      },
    );
  }
}

// class ReusableExpandableFab extends StatelessWidget {
//   final double fontSize;
//   final TextAlign textAlign;
//   final Function(double) onFontSizeChanged;
//   final Function(TextAlign) textAlignChanged;
//
//   const ReusableExpandableFab({
//     super.key,
//     required this.fontSize,
//     required this.textAlign,
//     required this.onFontSizeChanged,
//     required this.textAlignChanged,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return ExpandableFab(
//       distance: 80,
//       type: ExpandableFabType.up,
//       pos: ExpandableFabPos.values[0],
//       childrenAnimation: ExpandableFabAnimation.rotate,
//       openButtonBuilder: RotateFloatingActionButtonBuilder(
//         child: const Icon(Icons.add, size: 28),
//         fabSize: ExpandableFabSize.regular,
//         foregroundColor: Colors.white,
//         backgroundColor: AppColorConst.primaryColor,
//         shape: const CircleBorder(),
//       ),
//       closeButtonBuilder: DefaultFloatingActionButtonBuilder(
//         child: const Icon(Icons.close, size: 20),
//         fabSize: ExpandableFabSize.small,
//         foregroundColor: Colors.black,
//         backgroundColor: Colors.white,
//         shape: const CircleBorder(),
//       ),
//       children: [
//         // FloatingActionButton(
//         //   heroTag: "fab1",
//         //   shape: const CircleBorder(),
//         //   backgroundColor: AppColorConst.primaryColor,
//         //   foregroundColor: Colors.white,
//         //   child: const Icon(Icons.highlight),
//         //   onPressed: onHighlight,
//         // ),
//         // FloatingActionButton(
//         //   heroTag: "fab2",
//         //   shape: const CircleBorder(),
//         //   backgroundColor: AppColorConst.primaryColor,
//         //   foregroundColor: Colors.white,
//         //   child: const Icon(Icons.highlight_remove),
//         //   onPressed: onRemoveHighlight,
//         // ),
//         // FloatingActionButton(
//         //   heroTag: "fab3",
//         //   shape: const CircleBorder(),
//         //   backgroundColor: AppColorConst.primaryColor,
//         //   foregroundColor: Colors.white,
//         //   child: const Icon(Icons.color_lens),
//         //   onPressed: onPickColor,
//         // ),
//         FloatingActionButton(
//           heroTag: "fab4",
//           shape: const CircleBorder(),
//           backgroundColor: AppColorConst.primaryColor,
//           foregroundColor: Colors.white,
//           child: const Icon(Icons.format_align_center),
//           onPressed: () {
//             Utils().showTextAlignDialog(
//               context: context,
//               textAlign: textAlign,
//               textAlignChanged: textAlignChanged,
//             );
//           },
//         ),
//         FloatingActionButton(
//           heroTag: "fab5",
//           shape: const CircleBorder(),
//           backgroundColor: AppColorConst.primaryColor,
//           foregroundColor: Colors.white,
//           child: const Icon(Icons.text_fields),
//           onPressed: () {
//             Utils().showFontSizeDialog(
//               context: context,
//               fontSize: fontSize,
//               onFontSizeChanged: onFontSizeChanged,
//             );
//           },
//         ),
//       ],
//     );
//   }
// }
