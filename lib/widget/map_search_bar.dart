import 'package:ecowaste/model/dump.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/common/entity_card.dart';
import 'package:ecowaste/widget/search_bar_chips.dart';
import 'package:flutter/material.dart';

import '../app/ioc/ioc_container.dart';
import '../enums/entity_types.dart';
import '../service/dump_service.dart';

const double positionHorizontal = 20.0;

class MapSearchBar extends StatefulWidget {
  final List<Dump> dumps;
  final Function(Dump) onSelected;

  const MapSearchBar({
    super.key,
    required this.dumps,
    required this.onSelected,
  });

  @override
  _MapSearchBarState createState() => _MapSearchBarState();
}

class _MapSearchBarState extends State<MapSearchBar> {
  final TextEditingController _searchController = TextEditingController();
  final _dumpService = get<DumpService>();
  List<Dump> _filteredDumps = [];
  FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterDumps);
  }

  @override
  void dispose() {
    try {
      _searchController.dispose();
      _focusNode.dispose();
    } catch (e) {
      print('Error disposing search controller or focus node: $e');
    }
    super.dispose();
  }

  void _filterDumps() {
    final query = _searchController.text.toLowerCase();

    setState(() {
      _filteredDumps = widget.dumps.where((dump) {
        return dump.name.toLowerCase().contains(query) ||
            dump.description.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
        top: 60,
        left: positionHorizontal,
        right: positionHorizontal,
        child: Stack(
          children: [
            if (_focusNode.hasFocus) ...[
              GestureDetector(
                onTap: () {
                  FocusScope.of(context).unfocus();
                  _filteredDumps.clear();
                },
                child: Container(
                  color: Colors.transparent,
                  height: MediaQuery.of(context).size.height,
                  width: MediaQuery.of(context).size.width,
                ),
              ),
            ],
            Column(
              children: [
                Autocomplete<Dump>(
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    final query = textEditingValue.text.toLowerCase();
                    final startsWithQuery = widget.dumps.where(
                        (dump) => dump.name.toLowerCase().startsWith(query));
                    final containsQuery = widget.dumps.where((dump) =>
                        dump.name.toLowerCase().contains(query) &&
                        !dump.name.toLowerCase().startsWith(query));
                    return [...startsWithQuery, ...containsQuery];
                  },
                  displayStringForOption: (Dump option) => option.name,
                  onSelected: (Dump selectedDump) {
                    setState(() {
                      _filteredDumps.clear();
                      _searchController.clear();
                      widget.onSelected(selectedDump);
                    });
                  },
                  fieldViewBuilder: (BuildContext context,
                      TextEditingController fieldController,
                      FocusNode focusNode,
                      VoidCallback onFieldSubmitted) {
                    return _buildSearchInputField(
                        context, fieldController, focusNode, onFieldSubmitted);
                  },
                  optionsViewBuilder: (BuildContext context,
                      AutocompleteOnSelected<Dump> onSelected,
                      Iterable<Dump> options) {
                    return _buildResultList(context, onSelected, options);
                  },
                ),
                SearchBarChips(),
              ],
            ),
          ],
        ));
  }

  Widget _buildResultItem(Dump dump, AutocompleteOnSelected<Dump> onSelected) {
    return EntityCard(
      onCardTap: (Dump clickedDump) {
        setState(() {
          _filteredDumps.clear();
          _searchController.clear();
          onSelected(dump);
        });
      },
      smallImage: true,
      showChipRow: false,
      entityType: EntityTypes.dump,
      currentEntityStream: _dumpService.getDumpStreamById(dump.id),
    );
  }

  Widget _buildResultList(BuildContext context,
      AutocompleteOnSelected<Dump> onSelected, Iterable<Dump> options) {
    const resultItemHeight = 85.0;
    const borderRadius = 12.0;
    const maxListHeight = 300.0;

    return Align(
        alignment: Alignment.topLeft,
        child: Container(
          width: MediaQuery.of(context).size.width - (2 * positionHorizontal),
          height: options.length * resultItemHeight,
          constraints: BoxConstraints(maxHeight: maxListHeight),
          decoration: BoxDecoration(
            color: Theme.of(context).appColors.greenishWhite,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(borderRadius),
              bottomRight: Radius.circular(borderRadius),
            ),
          ),
          child: ListView.builder(
            padding: EdgeInsets.all(contentPadding / 2),
            itemCount: options.length,
            itemBuilder: (BuildContext context, int index) {
              final Dump option = options.elementAt(index);
              return _buildResultItem(option, onSelected);
            },
          ),
        ));
  }

  Widget _buildSearchInputField(
    BuildContext context,
    TextEditingController fieldController,
    FocusNode focusNode,
    VoidCallback onFieldSubmitted,
  ) {
    _focusNode = focusNode;
    return Stack(
      children: [
        TextField(
          controller: fieldController,
          focusNode: focusNode,
          style: TextStyle(color: Theme.of(context).appColors.nearBlack),
          decoration: InputDecoration(
            fillColor: Theme.of(context).appColors.searchBarColor,
            filled: true,
            hintText: 'Search places...',
            hintStyle: TextStyle(color: Theme.of(context).appColors.darkGrey),
            prefixIcon: Icon(Icons.search,
                color: Theme.of(context).appColors.nearBlack),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12.0),
                topRight: Radius.circular(12.0),
              ),
              borderSide: BorderSide(color: Colors.transparent, width: 0),
            ),
            contentPadding:
                EdgeInsets.only(top: 12, bottom: 12, left: 12, right: 40),
          ),
          onSubmitted: (_) {
            if (_filteredDumps.isNotEmpty) {
              setState(() {
                _filteredDumps.clear();
                _searchController.clear();
                fieldController.clear();
                widget.onSelected(_filteredDumps.first);
              });
            }
          },
        ),
        if (_focusNode.hasFocus) ...[
          Positioned(
            right: 10,
            top: 12,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _filteredDumps.clear();
                  _searchController.clear();
                  fieldController.clear();
                  FocusScope.of(context).unfocus();
                });
              },
              child: Icon(
                Icons.close,
                color: Theme.of(context).appColors.darkGrey,
              ),
            ),
          )
        ]
      ],
    );
  }
}
