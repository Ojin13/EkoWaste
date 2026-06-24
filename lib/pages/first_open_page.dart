import 'package:ecowaste/theme/dark_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';
import 'package:typewritertext/typewritertext.dart';

import 'general/fullscreen_page_template.dart';

class FirstOpenPage extends StatefulWidget {
  const FirstOpenPage({Key? key}) : super(key: key);

  @override
  _FirstOpenPageState createState() => _FirstOpenPageState();
}

class _FirstOpenPageState extends State<FirstOpenPage> {
  bool _typeDesc = false;
  bool _showButton = false;
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    _pageController.addListener(() {
      setState(() {
        _currentIndex = _pageController.page!.round();
      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FullscreenPageTemplate(
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    return SizedBox(
        height: 750,
        child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          scrollDirection: Axis.vertical,
          children: [_buildWelcome(), _buildPermissionAsk()],
        ));
  }

  Widget _buildPermissionAsk() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text("Give us permission to access your location",
            style: headingOneBold.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
      ],
    );
  }

  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(height: 100),
        Image.asset(
          'lib/assets/images/logo2.png',
          width: 200,
          fit: BoxFit.cover,
        ),
        SizedBox(height: 50),
        SizedBox(
          width: double.infinity,
          child: TypeWriter.text(
            'Welcome to EcoWaste',
            alignment: Alignment.center,
            textAlign: TextAlign.center,
            duration: const Duration(milliseconds: 50),
            onFinished: (TypeWriterValue value) {
              setState(() {
                _typeDesc = true;
              });
            },
            style: headingOneBold.copyWith(
                color: Theme.of(context).appColors.nearBlack),
          ),
        ),
        SizedBox(height: 2),
        if (_typeDesc) ...[
          SizedBox(
            width: double.infinity,
            child: TypeWriter.text(
              "We need your help to save the planet. But first, let's set you up and get your device ready!",
              alignment: Alignment.center,
              textAlign: TextAlign.center,
              onFinished: (TypeWriterValue value) {
                setState(() {
                  _showButton = true;
                });
              },
              duration: const Duration(milliseconds: 20),
              style: headingThree.copyWith(
                  color: Theme.of(context).appColors.darkGrey),
            ),
          ),
        ],
        SizedBox(height: 50),
        AnimatedOpacity(
          opacity: _showButton ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 500),
          child: ElevatedButton(
            onPressed: () {
              _pageController.nextPage(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut);
            },
            child: Text('Start your journey',
                style: headingTwo.copyWith(
                    color: Theme.of(context).appColors.greenishWhite)),
          ),
        ),
      ],
    );
  }
}
