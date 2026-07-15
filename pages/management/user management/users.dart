import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/pages/management/user%20management/add_or_edit_user.dart';
import 'package:resturantpos/widgets/simple_cupertino_dialog.dart';
import 'package:resturantpos/controllers/users and employees/users_controller.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../models/user.dart';

class UsersPage extends ConsumerStatefulWidget {
  const UsersPage({Key? key}) : super(key: key);

  @override
  ConsumerState<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends ConsumerState<UsersPage> {
  ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    scrollController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(usersProvider);
    final usersNotifier = ref.read(usersProvider.notifier);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
              context, CupertinoPageRoute(builder: (_) => const AddOrEditUser()));
          // Always refresh when coming back
          usersNotifier.refreshData();
        },
        child: Center(child: Icon(Icons.add, color: kTextColor)),
      ),
      appBar: AppBar(
        title: const LocaleText('Users'),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () async {
              await usersNotifier.refreshData();
            },
            icon: usersAsync.when(
              data: (_) => Icon(Icons.refresh, color: Theme.of(context).colorScheme.onSurface),
              loading: () => const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    color: kPrimaryColor, strokeWidth: 2),
              ),
              error: (_, __) => Icon(Icons.refresh, color: Theme.of(context).colorScheme.onSurface),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: Locales.string(context, 'Search'),
                prefixIcon: const Icon(Icons.search),
                border:
                    OutlineInputBorder(borderRadius: appSurfaceRadius),
              ),
              onChanged: usersNotifier.setSearch,
            ),
          ),
          Expanded(
            child: usersAsync.when(
              data: (users) {
                if (users.isEmpty) {
                  return const Center(child: LocaleText("No users"));
                }
                return ListView.builder(
                    controller: scrollController,
                    padding: EdgeInsets.symmetric(
                        vertical: 20, horizontal: kPaddingSmall),
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      return Card(
                        margin: EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: appSurfaceRadius),
                        elevation: 5,
                        child: Center(
                            child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Padding(
                                  padding: EdgeInsets.all(kPaddingSmall),
                                  child: Container(
                                    padding: EdgeInsets.all(kPaddingSmall),
                                    decoration: BoxDecoration(
                                        borderRadius: appSurfaceRadius,
                                        border: Border.all(
                                            color: kPrimaryColor, width: 3)),
                                    child: const Center(
                                        child: Icon(
                                      Icons.person,
                                      color: kPrimaryColor,
                                      size: 25,
                                    )),
                                  ),
                                ),
                                const SizedBox(
                                  width: 10,
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          users[index]["username"] ?? "",
                                          style: textLargeStyle.copyWith(color: kWhiteColor,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 18),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 5,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            PopupMenuButton(
                                itemBuilder: (BuildContext context) =>
                                    <PopupMenuEntry>[
                                      PopupMenuItem(
                                        child: const LocaleText("Delete"),
                                        onTap: () {
                                          Future.delayed(
                                              const Duration(milliseconds: 100),
                                              () {
                                            showCupertinoModalPopup(
                                                context: context,
                                                builder: (_) {
                                                  return SimpleCupertinoDialog(
                                                    alertText:
                                                        'Do you want to delete this user',
                                                    contentText: '',
                                                    yesPressed: () async {
                                                      showLoadingProgress(
                                                          context);
                                                      await usersNotifier
                                                          .deleteUser(
                                                              users[index]
                                                                  ["userId"]);
                                                      Navigator.pop(context);
                                                      Navigator.pop(context);
                                                    },
                                                  );
                                                });
                                          });
                                        },
                                      ),
                                      PopupMenuItem(
                                        child: const LocaleText('Edit'),
                                        onTap: () {
                                          Future.delayed(
                                              const Duration(milliseconds: 100),
                                              () {
                                            Navigator.push(
                                                context,
                                                CupertinoPageRoute(
                                                    builder: (_) => AddOrEditUser(
                                                        user: User.fromMap(
                                                            users[
                                                                index])))).then(
                                                (_) {
                                              // Refresh after editing
                                              usersNotifier.refreshData();
                                            });
                                          });
                                        },
                                      ),
                                    ])
                          ],
                        )),
                      );
                    });
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Error: $err"),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => usersNotifier.refreshData(),
                      child: const LocaleText("Retry"),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
