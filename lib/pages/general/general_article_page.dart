import 'package:ecowaste/model/article.dart';
import 'package:ecowaste/theme/dark_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/common/rounded_container.dart';
import 'package:flutter/material.dart';

import 'fullscreen_page_template.dart';

class GeneralArticlePage extends StatelessWidget {
  final String title;
  final List<Article> articles;
  const GeneralArticlePage(
      {super.key, required this.title, required this.articles});

  @override
  Widget build(BuildContext context) {
    return FullscreenPageTemplate(
      appBarTitle: title,
      body: Column(
        children: [
          for (var article in articles) ...[
            _buildArticle(article, context),
            SizedBox(height: 40),
          ]
        ],
      ),
    );
  }

  Widget _buildArticle(Article article, BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (article.subtitle != null) ...[
            Text(article.subtitle!,
                style: headingFour.copyWith(
                    color: Theme.of(context).appColors.baseGreen)),
          ],
          Text(article.title,
              style: headingTwo.copyWith(
                  color: Theme.of(context).appColors.nearBlack)),
          SizedBox(height: 5),
          Text(article.content,
              style: headingFour.copyWith(
                  color: Theme.of(context).appColors.darkGrey)),
          if (article.imageUrl != null) ...[
            SizedBox(height: 30),
            Center(
                child: RoundedContainer(
                    containerRadius: 20, child: Image.asset(article.imageUrl!)))
          ]
        ],
      ),
    );
  }
}
