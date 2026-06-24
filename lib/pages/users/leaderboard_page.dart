import 'package:ecowaste/model/user_data.dart';
import 'package:ecowaste/pages/general/fullscreen_page_template.dart';
import 'package:ecowaste/service/firebase/firebase_auth_service.dart';
import 'package:ecowaste/service/user_service.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:ecowaste/widget/simple_search_bar.dart';
import 'package:flutter/material.dart';

import '../../app/ioc/ioc_container.dart';
import '../../theme/dark_theme.dart';
import '../../widget/common/author_info_row.dart';

class LeaderboardPage extends StatefulWidget {
  final String title;

  const LeaderboardPage({super.key, this.title = "Leaderboard"});

  @override
  _LeaderboardPageState createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  final _userService = get<UserService>();
  List<UserData> _users = [];
  List<UserData> _filteredUsers = [];
  final TextEditingController _searchController = TextEditingController();
  final _authService = get<FirebaseAuthService>();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterUsers);

    _userService.usersStream.listen((users) {
      setStateIfMounted(() {
        _users = users;
        _filterUsers();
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
      appBarTitle: widget.title,
      body: StreamBuilder(
          stream: _userService.usersStream,
          builder: (context, snapshot) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    "Your current global position is ${_userService.getUserRank(_users, _authService.currentUser!.uid)}#. Report more dumps, organise events, create cleanup reports or assess reports of others to earn more points.",
                    style: headingThree.copyWith(
                        color: Theme.of(context).appColors.darkGrey)),
                Container(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: SimpleSearchBar(
                    hint: "Search users",
                    searchController: _searchController,
                  ),
                ),
                _buildListingBody(context, snapshot),
              ],
            );
          }),
    );
  }

  Widget _buildListingBody(
      BuildContext context, AsyncSnapshot<List<UserData>> users) {
    bool isLoading = !users.hasData;
    List<UserData> userList =
        isLoading ? [] : _userService.sortUsersByExperience(_users);

    return Container(
        color: Theme.of(context).appColors.greenishWhite,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  "${userList.length} result${userList.length == 1 ? '' : 's'}",
                  style: headingThree.copyWith(
                      color: Theme.of(context).appColors.nearBlack)),
              Divider(
                color: Theme.of(context).appColors.baseGrey,
              ),
              if (isLoading) ...[
                Center(child: CircularProgressIndicator()),
              ] else ...[
                for (UserData user in userList) ...[
                  Visibility(
                      visible: _filteredUsers.contains(user),
                      maintainState: true,
                      key: ValueKey("leaderboard_userId_${user.id}"),
                      child: Column(
                        children: [
                          AuthorInfoRow(
                            key: ValueKey("leaderboard_userId_${user.id}"),
                            isButton: true,
                            authorId: user.id,
                            showUserExp: true,
                            showPrefix: true,
                            openInRootNavigator: false,
                            bigUserIcon: true,
                            forcePrefixSize: true,
                            prefixText:
                                '${_userService.getUserRank(_users, user.id)}. ',
                            customColor:
                                user.id == _authService.currentUser?.uid
                                    ? Theme.of(context).appColors.nearBlack
                                    : null,
                          ),
                          SizedBox(height: 10)
                        ],
                      ))
                ],
              ],
            ],
          ),
        ));
  }

  void setStateIfMounted(VoidCallback fn) {
    if (mounted) {
      setState(fn);
    }
  }

  void _filterUsers() {
    final query = _searchController.text.toLowerCase();
    setStateIfMounted(() {
      _filteredUsers = _users.where((user) {
        return user.name.toLowerCase().contains(query) ||
            user.description.toLowerCase().contains(query);
      }).toList();
    });
  }
}
