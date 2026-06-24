import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/widget/dumps/dump_filter.dart';
import 'package:ecowaste/widget/buttons/filter_chip_button.dart';
import 'package:ecowaste/widget/icon_chip.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:flutter/material.dart';

import '../pages/dumps/dump_list_view.dart';

class SearchBarChips extends StatefulWidget {
  const SearchBarChips({super.key});

  @override
  _SearchBarChipsState createState() => _SearchBarChipsState();
}

class _SearchBarChipsState extends State<SearchBarChips> {
  bool _isFilterVisible = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.only(top: 5),
          child: SizedBox(
            height: 35,
            child: ListView(
              clipBehavior: Clip.none,
              scrollDirection: Axis.horizontal,
              children: [
                IconChip(
                  chipText: 'View places in list',
                  chipIcon: Icon(Icons.menu),
                  onPressed: pushRoute(context,
                      name: RouteNames.dumpListView.toString(),
                      page: DumpListView(
                        heading: 'Points of interest',
                      )),
                ),
                FilterChipButton(
                    isFilterVisible: _isFilterVisible,
                    onFilterChipPressed: (bool isFilterVisible) {
                      setState(() {
                        _isFilterVisible = isFilterVisible;
                      });
                    }),
              ],
            ),
          ),
        ),
        if (_isFilterVisible)
          Stack(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isFilterVisible = false;
                  });
                },
                child: Container(
                  color: Colors.transparent,
                  height: MediaQuery.of(context).size.height,
                  width: MediaQuery.of(context).size.width,
                ),
              ),
              DumpFilter(),
            ],
          )
      ],
    );
  }
}
