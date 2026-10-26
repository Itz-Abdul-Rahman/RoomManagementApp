import '/src/src.dart';

class SideBarWidget extends ConsumerStatefulWidget {
  const SideBarWidget({super.key, required this.controller});

  final SideMenuController controller;

  @override
  ConsumerState<SideBarWidget> createState() => _SideBarWidgetState();
}

class _SideBarWidgetState extends ConsumerState<SideBarWidget> {
  String? uid;
  UserModel? user;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init();
    });
  }

  _init() async {
    // user = await ref.read(userProviderController);
    // setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    user = ref.watch(userProviderController);
    return user == null
        ? Container()
        : Container(
          margin: const EdgeInsets.all(10),
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: SideMenu(
            controller: widget.controller,
            style: SideMenuStyle(
              backgroundColor: Colors.white,
              displayMode: SideMenuDisplayMode.auto,
              showHamburger: false,
              hoverColor: Colors.blue[100],
              selectedHoverColor: Colors.blue[100],
              selectedColor: AppColorConstants.canvasColor,
              selectedTitleTextStyle: const TextStyle(color: Colors.white),
              selectedIconColor: Colors.white,
            ),
            title: Column(
              children: [
                Tooltip(
                  message: user!.name,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: 60,
                      maxWidth: 60,
                    ),
                    child:
                        user?.avatarUrl?.isEmpty == true
                            ? Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(50),
                                color: AppColorConstants.actionColor,
                              ),
                              child: Center(
                                child: Text(
                                  user!.name[0],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            )
                            : Container(
                              height: 50,
                              width: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadiusGeometry.circular(35),
                                child: Image.network(
                                  fit: BoxFit.cover,
                                  user!.avatarUrl!,
                                ),
                              ),
                            ),
                  ),
                ),
                const Divider(indent: 8.0, endIndent: 8.0),
              ],
            ),
            items: <SideMenuItemType>[
              SideMenuItem(
                title: 'Dashboard',
                onTap: (index, _) {
                  widget.controller.changePage(index);
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.home),
              ),
              SideMenuItem(
                title: 'Profile',
                onTap: (index, _) {
                  widget.controller.changePage(index);
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.supervisor_account),
              ),
              SideMenuItem(
                title: 'Expences',
                onTap: (index, _) {
                  widget.controller.changePage(index);
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.attach_money),
              ),
              SideMenuItem(
                title: 'Messages',
                onTap: (index, _) {
                  widget.controller.changePage(index);
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.message_outlined),
              ),
              if (user!.isAdmin)
                SideMenuItem(
                  title: 'Meal Planner',
                  onTap: (index, _) {
                    widget.controller.changePage(index);
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.restaurant_menu_outlined),
                ),
              SideMenuItem(
                title: 'Logout',
                icon: const Icon(Icons.logout),
                onTap: (index, _) async {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        backgroundColor: Colors.white,
                        title: Text(
                          "Confirmation",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                        content: Text("Are you realy want to Logout??"),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              toast("Logout Canelled");
                            },
                            child: Text(
                              "CANCEL",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              final authController = ref.read(
                                authControllerProvider.notifier,
                              );

                              final success = await authController.logout();

                              if (!context.mounted) return;

                              if (success) {
                                toast("Logout successful ✅");
                              }
                              // Navigator.pop(context);
                            },
                            child: Text(
                              "OK",
                              style: TextStyle(
                                color: AppColorConstants.accentCanvasColor,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ],
          ),
        );
  }
}
