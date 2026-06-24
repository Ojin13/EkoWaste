import 'package:ecowaste/enums/route_names.dart';
import 'package:ecowaste/enums/snackbar_types.dart';
import 'package:ecowaste/functions/pushNamedMaterialRoute.dart';
import 'package:ecowaste/pages/general/fullscreen_page_template.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/utils/dump_properties_config.dart';
import 'package:ecowaste/widget/buttons/labeled_radio.dart';
import 'package:ecowaste/widget/common/author_info_row.dart';
import 'package:ecowaste/widget/common/bottom_action_panel.dart';
import 'package:ecowaste/widget/buttons/close_icon.dart';
import 'package:ecowaste/widget/images/image_upload_preview.dart';
import 'package:ecowaste/widget/input_field.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../app/ioc/ioc_container.dart';
import '../../enums/entity_types.dart';
import '../../model/dump.dart';
import '../../service/dump_service.dart';
import '../../service/firebase/firebase_auth_service.dart';
import '../../service/firebase/firebase_storage_service.dart';
import '../../service/user_service.dart';
import '../../functions/confirmation_dialog.dart';
import '../../widget/dumps/dump_chip_row.dart';
import '../../widget/fancy_slider.dart';
import '../../widget/location_list_tiles.dart';
import '../../functions/notification_snackbar.dart';

class NewDumpPage extends StatefulWidget {
  final double currentLatitude;
  final double currentLongitude;
  final Function? onSubmit;
  final Dump? existingDump;

  const NewDumpPage(
      {super.key,
      required this.currentLatitude,
      required this.currentLongitude,
      this.onSubmit,
      this.existingDump});

  @override
  _NewDumpPageState createState() => _NewDumpPageState();
}

class _NewDumpPageState extends State<NewDumpPage> {
  final _dumpService = get<DumpService>();
  final _authService = get<FirebaseAuthService>();
  final _firebaseStorage = get<FirebaseStorageService>();
  final _userService = get<UserService>();
  late Dump newDump;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _readableAddressController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    newDump = _createtempNewDump();
  }

  @override
  Widget build(BuildContext context) {
    return FullscreenPageTemplate(
      appBarLeading: CloseIcon(),
      bottomActionMenu: _buildBottomActionMenu(),
      body: _buildPage(),
    );
  }

  Widget _buildBottomActionMenu() {
    return BottomActionPanel(
      backgroundColor: Theme.of(context).appColors.chipGreen,
      children: [_buildSubmitButton()],
    );
  }

  Widget _buildPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ..._buildNewDumpHeader(),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildEntityTypeInput(),
              if (newDump.isBin) ...[
                _buildBinTypeInput(),
              ],
              _buildNameInput(),
              _buildDescInput(),
              _buildDumpGallery(),
              _buildReadableAddressInput(),
              if (!newDump.isBin) ...[
                _buildTerrainDifficultySlider(),
                _buildDumpSizeSlider(),
                _buildMaterialGrid()
              ]
            ],
          ),
        ),
        SizedBox(height: 20),
      ],
    );
  }

  Dump _createtempNewDump() {
    if (widget.existingDump != null) {
      return widget.existingDump!;
    }

    Dump newDump = Dump(
        name: '',
        description: '',
        id: Uuid().v4(),
        createdByUser: _authService.getCurrentUserUuid(),
        position: LatLng(widget.currentLatitude, widget.currentLongitude),
        createdDate: DateTime.now());

    return newDump;
  }

  List<Widget> _buildNewDumpHeader() {
    return [
      Text(_getHeader(),
          style: headingOneBold.copyWith(
              color: Theme.of(context).appColors.nearBlack)),
      AuthorInfoRow(
        authorId: _authService.getCurrentUserUuid(),
        authorInfoPrefix: 'by: ',
        optionalDateInfo:
            '${DateTime.now().day}.${DateTime.now().month}. ${DateTime.now().year}',
      ),
      DumpChipRow(dump: newDump),
      LocationListTiles(
        position: newDump.position,
        readableAddress:
            newDump.readableAddress ?? 'No readable address provided',
      ),
    ];
  }

  String _getHeader() {
    String result = "";

    if (widget.existingDump == null) {
      result = "Add new ";
    } else {
      result = "Edit ";
    }

    if (newDump.isBin) {
      result += "recycling bin";
    } else {
      result += "dump";
    }

    return result;
  }

  Widget _buildSubmitButton() {
    if (widget.existingDump == null) {
      return Center(child: _buildCreateUpdateButton());
    } else {
      return Expanded(
          child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [_buildCreateUpdateButton(), _buildDeleteButton()],
      ));
    }
  }

  Widget _buildCreateUpdateButton() {
    return ElevatedButton.icon(
        style: ElevatedButton.styleFrom(padding: EdgeInsets.all(10)),
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            if (widget.onSubmit != null) {
              widget.onSubmit!(newDump);
            }

            if (widget.existingDump == null) {
              showSnackBar(context,
                  "${newDump.isBin ? 'Bin' : 'Dump'} created successfully!");
              _dumpService.createDumpDocument(newDump);
              _firebaseStorage.massUploadImages(newDump, EntityTypes.dump);
            } else {
              showSnackBar(context,
                  "${newDump.isBin ? 'Bin' : 'Dump'} updated successfully!");
              _dumpService.updateDumpDocument(newDump);
            }

            const int pointsForNewDump = 25;
            _userService.addExperiencePoints(
                _authService.currentUser!.uid, pointsForNewDump);

            Navigator.pop(context);
          } else {
            showSnackBar(context, "Fill all fields.",
                type: SnackbarTypes.error);
          }
        },
        icon: Icon(
          Icons.done,
          color: Theme.of(context).appColors.greenishWhite,
          size: 20,
        ),
        label: Text(
            widget.existingDump == null
                ? 'Add new ${newDump.isBin ? 'recycling bin' : 'dump'}'
                : 'Update ${newDump.isBin ? 'bin' : 'dump'}',
            style: headingFive.copyWith(
                color: Theme.of(context).appColors.greenishWhite)));
  }

  Widget _buildDeleteButton() {
    return ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
            padding: EdgeInsets.all(10),
            backgroundColor: Theme.of(context).appColors.deleteRed),
        onPressed: () {
          _showDeleteDialog();
        },
        icon: Icon(
          Icons.delete,
          color: Theme.of(context).appColors.greenishWhite,
          size: 20,
        ),
        label: Text('Delete ${newDump.isBin ? 'bin' : 'dump'}',
            style: headingFive.copyWith(
                color: Theme.of(context).appColors.greenishWhite)));
  }

  void _showDeleteDialog() {
    return showConfirmationDialog(
      context,
      'Delete ${newDump.isBin ? 'bin' : 'dump'}',
      'Are you sure you want to delete this ${newDump.isBin ? 'bin' : 'dump'}?',
      'Delete',
      () {
        showSnackBar(
            context, "${newDump.isBin ? 'bin' : 'dump'} deleted successfully!");

        _dumpService.deleteDump(newDump.id);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          safePopUntil(context, RouteNames.dumpListView.toString());
        });
      },
    );
  }

  Widget _buildNameInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.0),
        Text('Name',
            style: headingThree.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        Padding(padding: EdgeInsets.only(bottom: 5)),
        InputField(
            textEditingController: _nameController,
            initialText: newDump.name,
            hint:
                'How shall we call this ${newDump.isBin ? 'recycling bin' : 'dump'}?',
            label: '',
            onChanged: (value) {
              newDump = newDump.copyWith(name: value);
            },
            maxLines: 1,
            validatorMessage: 'Please enter a name for the dump'),
      ],
    );
  }

  Widget _buildDescInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.0),
        Text('${newDump.isBin ? 'Recycling bin' : 'Dump'} description',
            style: headingThree.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        Padding(padding: EdgeInsets.only(bottom: 5)),
        InputField(
            textEditingController: _descriptionController,
            initialText: newDump.description,
            hint:
                'Write about how it looks like. Is it safe? How can people get there?',
            label: '',
            onChanged: (value) {
              newDump = newDump.copyWith(description: value);
            },
            maxLines: 3,
            validatorMessage: 'Please enter description of this dump'),
      ],
    );
  }

  Widget _buildDumpGallery() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.0),
        // Allow image upload only if not editing existing dump
        if (widget.existingDump == null) ...[
          ImageUploadPreview(
              newEntity: newDump,
              imageIdsFuture: _firebaseStorage.fetchEntityImages(
                  entity: newDump, entityType: EntityTypes.dump),
              onLocalImageAdded: (Dump dumpWithNewImage) {
                setState(() {
                  newDump =
                      newDump.copyWith(imageIds: dumpWithNewImage.imageIds);
                });
              })
        ],
      ],
    );
  }

  Widget _buildBinTypeInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.0),
        Text('Recycled material',
            style: headingThree.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        Padding(padding: EdgeInsets.only(bottom: 5)),
        Row(
          children: [
            LabeledRadio(
              label: "Glass",
              onChanged: (EntityTypes newValue) {
                setState(() {
                  newDump = newDump.copyWith(binType: EntityTypes.glassBin);
                });
              },
              value: EntityTypes.glassBin,
              currentValue: newDump.binType,
            ),
            SizedBox(width: 10),
            LabeledRadio(
              label: "Plastic",
              onChanged: (EntityTypes newValue) {
                setState(() {
                  newDump = newDump.copyWith(binType: EntityTypes.plasticBin);
                });
              },
              value: EntityTypes.plasticBin,
              currentValue: newDump.binType,
            ),
            SizedBox(width: 10),
            LabeledRadio(
              label: "Paper",
              onChanged: (EntityTypes newValue) {
                setState(() {
                  newDump = newDump.copyWith(binType: EntityTypes.paperBin);
                });
              },
              value: EntityTypes.paperBin,
              currentValue: newDump.binType,
            ),
          ],
        ),
        Divider(
          color: Theme.of(context).appColors.baseGrey,
          thickness: 1,
        ),
      ],
    );
  }

  Widget _buildReadableAddressInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.0),
        Text('Readable address',
            style: headingThree.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        Padding(padding: EdgeInsets.only(bottom: 5)),
        InputField(
            textEditingController: _readableAddressController,
            initialText: newDump.readableAddress ?? '',
            hint: 'Something like Street name 123',
            label: '',
            onChanged: (value) {
              newDump = newDump.copyWith(readableAddress: value);
            },
            allowEmptyValue: false,
            maxLines: 1,
            validatorMessage: 'Please enter a readable address for this dump'),
      ],
    );
  }

  Widget _buildTerrainDifficultySlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.0),
        Text('Terrain difficulty',
            style: headingThree.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        Padding(padding: EdgeInsets.only(bottom: 5)),
        FancySlider(
          min: 1,
          max: 5,
          divisions: 4,
          initialValue: newDump.terrainDifficulty.toDouble(),
          showOnlyMinMax: false,
          onChanged: (value) {
            setState(() {
              newDump = newDump.copyWith(
                terrainDifficulty: value.toInt(),
              );
            });
          },
          labels: _dumpService.terrainDifficultyLabels,
          icons: [
            Icons.terrain,
            Icons.terrain,
            Icons.terrain,
            Icons.terrain,
            Icons.terrain,
          ],
        ),
      ],
    );
  }

  Widget _buildMaterialGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 32.0),
        Text('Dump materials',
            style: headingThree.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        Padding(padding: EdgeInsets.only(bottom: 15)),
        SizedBox(
          height: DumpPropertiesConfig.dumpMaterials.length / 3 * 68,
          child: GridView.count(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            crossAxisSpacing: 5,
            mainAxisSpacing: 5,
            crossAxisCount: 3,
            childAspectRatio: 2,
            children: [
              for (var material in DumpPropertiesConfig.dumpMaterials)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      if (newDump.materialIds.contains(material.id)) {
                        newDump = newDump.copyWith(
                            materialIds: newDump.materialIds
                                .where((id) => id != material.id)
                                .toSet());
                      } else {
                        newDump = newDump.copyWith(
                            materialIds: {...newDump.materialIds, material.id});
                      }
                    });
                  },
                  child: Container(
                      padding: EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(
                          Radius.circular(10),
                        ),
                        color: newDump.materialIds.contains(material.id)
                            ? Theme.of(context).appColors.baseGreen
                            : Theme.of(context).appColors.chipGreen,
                      ),
                      child: Center(
                        child: Text(
                          material.name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: newDump.materialIds.contains(material.id)
                                ? Theme.of(context).appColors.baseWhite
                                : Theme.of(context).appColors.darkGrey,
                          ),
                        ),
                      )),
                )
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDumpSizeSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.0),
        Text('Dump size',
            style: headingThree.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        Padding(padding: EdgeInsets.only(bottom: 5)),
        FancySlider(
          min: 1,
          max: 5,
          divisions: 4,
          initialValue: newDump.areaSize.toDouble(),
          showOnlyMinMax: false,
          onChanged: (value) {
            setState(() {
              newDump = newDump.copyWith(
                areaSize: value.toInt(),
              );
            });
          },
          labels: _dumpService.dumpSizeLabels,
          icons: [
            Icons.photo_size_select_small_sharp,
            Icons.photo_size_select_small_sharp,
            Icons.photo_size_select_small_sharp,
            Icons.photo_size_select_small_sharp,
            Icons.photo_size_select_small_sharp,
          ],
        ),
      ],
    );
  }

  Widget _buildEntityTypeInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.0),
        Text('Entity type',
            style: headingThree.copyWith(
                color: Theme.of(context).appColors.nearBlack)),
        Padding(padding: EdgeInsets.only(bottom: 5)),
        Row(
          children: [
            LabeledRadio(
              label: "Dump",
              onChanged: (bool newValue) {
                setState(() {
                  newDump = newDump.copyWith(isBin: newValue);
                });
              },
              value: false,
              currentValue: newDump.isBin,
            ),
            SizedBox(width: 10),
            LabeledRadio(
              label: "Recycling bin",
              onChanged: (bool newValue) {
                setState(() {
                  newDump = newDump.copyWith(isBin: newValue);
                });
              },
              value: true,
              currentValue: newDump.isBin,
            ),
          ],
        )
      ],
    );
  }
}
