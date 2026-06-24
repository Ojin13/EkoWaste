import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

class SimpleSearchBar extends StatelessWidget {
  final TextEditingController searchController;
  final Function? onSearch;
  final Color? customColor;
  final String hint;
  const SimpleSearchBar({
    super.key,
    required this.searchController,
    this.onSearch,
    this.customColor,
    this.hint = 'Search...',
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: searchController,
      style: TextStyle(color: Theme.of(context).appColors.nearBlack),
      decoration: InputDecoration(
        fillColor: customColor ?? Theme.of(context).appColors.searchBarColor,
        filled: true,
        hintText: hint,
        hintStyle: TextStyle(color: Theme.of(context).appColors.darkGrey),
        prefixIcon:
            Icon(Icons.search, color: Theme.of(context).appColors.nearBlack),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.0),
          borderSide: BorderSide(color: Colors.black, width: 1),
        ),
        contentPadding: EdgeInsets.all(15.0),
      ),
    );
  }
}
