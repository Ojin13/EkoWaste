import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

class FancySlider extends StatefulWidget {
  final Function(double) onChanged;
  final double min;
  final double max;
  final int divisions;
  final double? initialValue;
  final List<IconData>? icons;
  final List<String>? labels;
  final bool showOnlyMinMax;

  const FancySlider({
    super.key,
    required this.onChanged,
    required this.min,
    required this.max,
    required this.divisions,
    required this.initialValue,
    this.icons,
    this.labels,
    this.showOnlyMinMax = false,
  });

  @override
  _FancySliderState createState() => _FancySliderState();
}

class _FancySliderState extends State<FancySlider> {
  double currentSliderValue = 0;

  @override
  void initState() {
    super.initState();
    currentSliderValue = widget.initialValue ?? widget.min;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        children: [
          Slider(
            value: currentSliderValue,
            min: widget.min,
            max: widget.max,
            divisions: widget.divisions,
            onChanged: (double value) {
              setState(() {
                currentSliderValue = value;
                widget.onChanged(value);
              });
            },
          ),
          Padding(
              padding: EdgeInsets.only(top: 8, left: 5, right: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (!widget.showOnlyMinMax && widget.labels != null) ...{
                    for (int i = 0; i < widget.icons!.length; i++) ...{
                      Container(
                        child: SizedBox(
                          child: Column(
                            children: [
                              Icon(
                                widget.icons![i],
                                size: 20,
                                color: Theme.of(context).appColors.darkGreen,
                              ),
                              Text(
                                widget.labels![i],
                                style: headingSix.copyWith(
                                    color: Theme.of(context)
                                        .appColors
                                        .nearBlack
                                        .withOpacity(0.75)),
                              ),
                            ],
                          ),
                        ),
                      )
                    }
                  },
                  if (widget.showOnlyMinMax) ...{
                    Text(
                      widget.labels != null
                          ? widget.labels!.first
                          : widget.min.toString(),
                      style: headingFour,
                    ),
                    Text(
                      widget.labels != null
                          ? widget.labels!.last
                          : widget.max.toString(),
                      style: headingFour,
                    )
                  },
                ],
              )),
        ],
      ),
    );
  }
}
