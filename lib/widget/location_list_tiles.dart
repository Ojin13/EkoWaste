import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../model/dump.dart';
import '../theme/light_theme.dart';

class LocationListTiles extends StatelessWidget {
  final LatLng? position;
  final String? readableAddress;
  final Color? textColor;
  const LocationListTiles(
      {super.key, this.position, this.readableAddress, this.textColor});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (position != null) ...[
          _buildCustomListTile(
            _locationToCoordinates(position!, 3),
            Icons.location_on,
            context,
          )
        ],
        if (readableAddress != null) ...[
          _buildCustomListTile(
              readableAddress!,
              position == null ? Icons.location_on : Icons.location_city,
              context)
        ]
      ],
    );
  }

  String _locationToCoordinates(LatLng latLng, int decimals) {
    String latSymbol = latLng.latitude >= 0 ? 'N' : 'S';
    String lonSymbol = latLng.longitude >= 0 ? 'E' : 'W';

    double absLat = latLng.latitude.abs();
    double absLon = latLng.longitude.abs();

    String coordinates =
        '${absLat.toStringAsFixed(decimals)}° $latSymbol, ${absLon.toStringAsFixed(decimals)}° $lonSymbol';
    return coordinates;
  }

  Widget _buildCustomListTile(
      String text, IconData icon, BuildContext context) {
    double defaultIconPadding = 4;
    return Container(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Transform.translate(
              offset: Offset(-defaultIconPadding, 0),
              child: Icon(
                icon,
                color: Theme.of(context).appColors.baseGreen,
              )),
          Text(text,
              style: headingFour.copyWith(
                  color: textColor ?? Theme.of(context).appColors.darkGrey)),
        ],
      ),
    );
  }
}
