import 'package:ecowaste/app/ioc/ioc_container.dart';
import 'package:ecowaste/enums/sort_by_values.dart';
import 'package:ecowaste/model/dump.dart';
import 'package:ecowaste/pages/general/fullscreen_page_template.dart';
import 'package:ecowaste/service/dump_service.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/dumps/dump_filter.dart';
import 'package:ecowaste/widget/common/entity_card.dart';
import 'package:ecowaste/widget/buttons/filter_chip_button.dart';
import 'package:ecowaste/widget/simple_search_bar.dart';
import 'package:ecowaste/widget/sort_by_dropdown.dart';
import 'package:flutter/material.dart';

import '../../enums/entity_types.dart';

class DumpListView extends StatefulWidget {
  final String heading;
  final Function? onDumpSelect;

  const DumpListView({super.key, this.heading = '', this.onDumpSelect});

  @override
  _DumpListViewState createState() => _DumpListViewState();
}

class _DumpListViewState extends State<DumpListView> {
  final _dumpService = get<DumpService>();
  List<Dump> _dumps = [];
  List<Dump> _filteredDumps = [];
  final TextEditingController _searchController = TextEditingController();
  SortByValues _sortBy = SortByValues.distance;
  bool _ascendingOrder = true;
  bool _isFilterVisible = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterDumps);

    _getDumpList().listen((dumps) {
      setStateIfMounted(() {
        _dumps = dumps;
        _filteredDumps =
            _dumpService.sortDumpsBy(_dumps, _sortBy, _ascendingOrder);
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FullscreenPageTemplate(
      includePadding: false,
      appBarTitle: widget.heading,
      body: _buildPageBody(),
    );
  }

  Widget _buildPageBody() {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
            child: SizedBox(
          height: 0,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: contentPadding),
            child: ListView.separated(
              separatorBuilder: (context, index) => Divider(
                color: Theme.of(context).appColors.chipGreen,
                thickness: 2,
              ),
              itemCount: _filteredDumps.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: EdgeInsets.symmetric(vertical: 5),
                  padding:
                      _getListViewItemPadding(index, _filteredDumps.length),
                  child: EntityCard(
                    entityType: EntityTypes.dump,
                    currentEntityStream: _dumpService
                        .getDumpStreamById(_filteredDumps[index].id),
                    onCardTap: widget.onDumpSelect,
                  ),
                );
              },
            ),
          ),
        )),
      ],
    );
  }

  void _filterDumps() {
    final query = _searchController.text.toLowerCase();
    setStateIfMounted(() {
      _filteredDumps = _dumps.where((dump) {
        return dump.name.toLowerCase().contains(query) ||
            dump.description.toLowerCase().contains(query);
      }).toList();
    });
  }

  Stream<List<Dump>> _getDumpList() {
    return _dumpService.getFilteredDumpsStream();
  }

  Widget _buildResultsRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.only(top: 5),
              child: Text(
                '${_filteredDumps.length} results:',
                style: headingTwo.copyWith(
                    color: Theme.of(context).appColors.nearBlack),
              ),
            ),
            Container(
                padding: EdgeInsets.only(top: 0),
                child: FilterChipButton(
                    chipText: 'Filter places',
                    onFilterChipPressed: (bool isFilterVisible) {
                      setStateIfMounted(() {
                        _isFilterVisible = isFilterVisible;
                      });
                    })),
          ],
        ),
        Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SortByDropdown(
                lable: 'Sort by:',
                initialValue: SortByValues.distance,
                dropdownValues: [
                  SortByValues.distance,
                  SortByValues.size,
                  SortByValues.difficulty,
                ],
                onSortByChange: (value) {
                  setStateIfMounted(() {
                    _sortBy = value;
                    _filteredDumps = _dumpService.sortDumpsBy(
                        _dumps, _sortBy, _ascendingOrder);
                  });
                }),
            SizedBox(height: 3),
            SortByDropdown(
                lable: 'Order by:',
                initialValue: SortByValues.ascending,
                dropdownValues: [
                  SortByValues.ascending,
                  SortByValues.descending,
                ],
                onSortByChange: (value) {
                  setStateIfMounted(() {
                    if (value == SortByValues.ascending) {
                      _ascendingOrder = true;
                    } else {
                      _ascendingOrder = false;
                    }
                    _filteredDumps = _dumpService.sortDumpsBy(
                        _dumps, _sortBy, _ascendingOrder);
                  });
                }),
          ],
        )
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
        padding: EdgeInsets.symmetric(horizontal: contentPadding),
        child: Column(
          children: [
            SizedBox(height: 10),
            SimpleSearchBar(
              searchController: _searchController,
              hint: "Search places...",
            ),
            SizedBox(height: 10),
            _buildResultsRow(),
            if (_isFilterVisible) DumpFilter(),
            SizedBox(height: 10),
            Divider(
              color: Theme.of(context).appColors.baseGrey,
              thickness: 2,
              height: 0,
              indent: 0,
            ),
          ],
        ));
  }

  EdgeInsetsGeometry _getListViewItemPadding(int index, int maxLen) {
    return EdgeInsets.only(
      bottom: index == _filteredDumps.length - 1 ? bottomMenuHeight : 0,
      top: index == 0 ? 5 : 0,
    );
  }

  void setStateIfMounted(VoidCallback fn) {
    if (mounted) {
      setState(fn);
    }
  }
}
