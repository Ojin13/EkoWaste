import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

import '../theme/light_theme.dart';

class InputField extends StatefulWidget {
  final TextEditingController textEditingController;
  final String hint;
  final String label;
  final Function(String)? onChanged;
  final int maxLines;
  final String validatorMessage;
  final bool allowEmptyValue;
  bool hideText;
  final String initialText;
  final FormFieldValidator? customValidator;

  InputField(
      {super.key,
      required this.textEditingController,
      required this.hint,
      required this.maxLines,
      required this.validatorMessage,
      required this.label,
      this.onChanged,
      this.customValidator,
      this.allowEmptyValue = false,
      this.hideText = false,
      this.initialText = ''}) {
    textEditingController.text = initialText;
  }

  @override
  _InputFieldState createState() => _InputFieldState();
}

class _InputFieldState extends State<InputField> {
  bool textHidden = false;

  @override
  void initState() {
    textHidden = widget.hideText;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        TextFormField(
          controller: widget.textEditingController,
          obscureText: textHidden,
          style: TextStyle(color: Theme.of(context).appColors.nearBlack),
          decoration: InputDecoration(
            contentPadding: getPadding(),
            labelStyle: headingFour.copyWith(
                color: Theme.of(context).appColors.nearBlack),
            hintText: widget.hint,
            hintStyle: headingFour.copyWith(
                color: Theme.of(context).appColors.darkGrey),
            filled: true,
            fillColor: Theme.of(context).appColors.chipGreen,
            // Light green background
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15.0),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15.0),
              borderSide: BorderSide.none,
            ),
          ),
          maxLines: widget.maxLines,
          onChanged: widget.onChanged,
          validator: widget.customValidator ??
              (value) {
                if (value == null || value.isEmpty) {
                  if (widget.allowEmptyValue) {
                    return null;
                  }
                  return widget.validatorMessage;
                }
                return null;
              },
        ),
        if (widget.hideText) ...[
          Positioned(
            right: 10,
            top: 12,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  textHidden = !textHidden;
                });
              },
              child: Icon(
                textHidden ? Icons.visibility : Icons.visibility_off,
                color: Theme.of(context).appColors.darkGrey,
              ),
            ),
          )
        ]
      ],
    );
  }

  EdgeInsetsGeometry getPadding() {
    if (widget.hideText) {
      return EdgeInsets.only(left: 15, right: 50, top: 5, bottom: 5);
    }

    return EdgeInsets.symmetric(horizontal: 15, vertical: 5);
  }
}
