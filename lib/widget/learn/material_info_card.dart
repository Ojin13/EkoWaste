import 'package:ecowaste/model/material_card_data.dart';
import 'package:ecowaste/model/material_info.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/common/rounded_container.dart';
import 'package:ecowaste/widget/common/skeletonizer_template.dart';
import 'package:flutter/material.dart';

class MaterialInfoCard extends StatelessWidget {
  final Stream<MaterialInfo?> currentMaterialInfoStream;
  const MaterialInfoCard({super.key, required this.currentMaterialInfoStream});

  @override
  Widget build(BuildContext context) {
    const cardBorderRadius = 20.0;

    return Container(
      margin: EdgeInsets.only(right: 15),
      child: RoundedContainer(
        containerRadius: cardBorderRadius,
        backgroundColor: Theme.of(context).appColors.chipGreen,
        child: SizedBox(
          width: 300,
          child: StreamBuilder(
            stream: currentMaterialInfoStream,
            builder: (context, snapshot) {
              final MaterialInfo materialInfo =
                  snapshot.data ?? MaterialInfo.empty();
              List<MaterialCardData> cardData = prepareCardData(materialInfo);

              return SkeletonizerTemplate(
                  isLoading: !snapshot.hasData,
                  child: Container(
                    padding: EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RoundedContainer(
                            containerRadius: cardBorderRadius,
                            child: Image.asset(
                              'lib/assets/images/logo.png',
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            )),
                        SizedBox(height: 10),
                        Text(materialInfo.name,
                            style: headingOne.copyWith(
                                color: Theme.of(context).appColors.nearBlack)),
                        SizedBox(height: 10),
                        for (int i = 0; i < cardData.length; i++) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(cardData[i].icon,
                                      color: Theme.of(context)
                                          .appColors
                                          .baseGreen),
                                  SizedBox(width: 5),
                                  Text('${cardData[i].name}: ',
                                      style: headingFour.copyWith(
                                          color: Theme.of(context)
                                              .appColors
                                              .nearBlack)),
                                ],
                              ),
                              Flexible(
                                child: Text(
                                  ' ${cardData[i].value} ${cardData[i].valuePostfix}',
                                  style: headingFour.copyWith(
                                      color: Theme.of(context)
                                          .appColors
                                          .baseGreen),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              )
                            ],
                          ),
                          SizedBox(height: 5),
                        ],
                      ],
                    ),
                  ));
            },
          ),
        ),
      ),
    );
  }

  String getLevelText(int radiationLevel) {
    if (radiationLevel == 0) {
      return 'None';
    } else if (radiationLevel == 1) {
      return 'Low';
    } else if (radiationLevel == 2) {
      return 'Medium';
    } else if (radiationLevel == 3) {
      return 'High';
    } else {
      return 'Very high';
    }
  }

  List<MaterialCardData> prepareCardData(MaterialInfo materialInfo) {
    return [
      MaterialCardData(
        value: materialInfo.decompositionTime,
        name: 'Decomposition',
        valuePostfix: 'years',
        icon: Icons.hourglass_bottom,
      ),
      MaterialCardData(
        value: materialInfo.waterLitersToProduce,
        name: 'Water to produce',
        valuePostfix: 'L',
        icon: Icons.water_drop,
      ),
      MaterialCardData(
        value: getLevelText(materialInfo.radiationLevel),
        name: 'Radiation',
        valuePostfix: '',
        icon: Icons.waves,
      ),
      MaterialCardData(
        value: getLevelText(materialInfo.environmentToxicity),
        name: 'Toxicity',
        valuePostfix: '',
        icon: Icons.warning,
      ),
      MaterialCardData(
        value: materialInfo.carbonFootprint,
        name: 'Footprint',
        valuePostfix: 'CO₂/kg',
        icon: Icons.cloud,
      ),
      MaterialCardData(
        value: materialInfo.usage,
        name: 'Usage',
        valuePostfix: '',
        icon: Icons.question_mark,
      ),
    ];
  }
}
