import 'package:ecowaste/widget/simple_search_bar.dart';
import 'package:flutter/material.dart';

import '../app/ioc/ioc_container.dart';
import '../model/material_info.dart';
import '../service/material_info_service.dart';
import '../theme/light_theme.dart';
import 'learn/material_info_card.dart';

class MaterialCardsListing extends StatefulWidget {
  const MaterialCardsListing({Key? key}) : super(key: key);

  @override
  _MaterialCardsListingState createState() => _MaterialCardsListingState();
}

class _MaterialCardsListingState extends State<MaterialCardsListing> {
  final _materialInfoService = get<MaterialInfoService>();

  List<MaterialInfo> _materials = [];
  List<MaterialInfo> _filteredMaterials = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterMaterials);
    _materialInfoService.materialInfoStream.listen((materials) {
      if (mounted) {
        setState(() {
          _materials = materials;
          _filteredMaterials = materials;
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SimpleSearchBar(
          hint: "Search materials",
          searchController: _searchController,
          onSearch: (String search) {},
        ),
        StreamBuilder(
            stream: _materialInfoService.materialInfoStream,
            builder: (context, snapshot) {
              return Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: SizedBox(
                      width: double.infinity,
                      height: 470,
                      child: ListView.builder(
                        clipBehavior: Clip.none,
                        scrollDirection: Axis.horizontal,
                        itemCount: _filteredMaterials.length,
                        itemBuilder: (context, i) {
                          return MaterialInfoCard(
                              currentMaterialInfoStream: _materialInfoService
                                  .getMaterialInfoStreamById(
                                      _filteredMaterials[i].id));
                        },
                      )));
            }),
      ],
    );
  }

  void _filterMaterials() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredMaterials = _materials.where((event) {
        return event.name.toLowerCase().contains(query) ||
            event.description.toLowerCase().contains(query);
      }).toList();
    });
  }
}
