import '/src/src.dart';

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  PageController pageController = PageController();
  SideMenuController sideMenu = SideMenuController();
  String? uid;
  UserModel? user;
  bool isLoaded = false;

  @override
  void initState() {
    super.initState();
    sideMenu.addListener((index) {
      pageController.jumpToPage(index);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init();
    });
  }

  _init() async {
    isLoaded = false;
    uid = getStringAsync("uid");
    if (uid == null || uid!.isEmpty) {
      toast("Invalid UID");
      return;
    }
    user = await ref.read(userProviderController.notifier).fetchUser(uid!);
    if (mounted) {
      isLoaded = true;
      setState(() {});
    }
  }

  @override
  void dispose() {
    pageController.dispose();
    sideMenu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            "Room Mates",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
          ),
          elevation: 0,
          centerTitle: true,
          backgroundColor: AppColorConstants.canvasColor,
          leading: Builder(
            builder:
                (context) => IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
          ),
        ),
        drawer: SideBarWidget(controller: sideMenu),
        body:
            isLoaded
                ? PageView(
                  physics: const NeverScrollableScrollPhysics(),
                  controller: pageController,
                  children: [
                    Dashboard(),
                    UserView(),
                    ExpencesView(),
                    Container(
                      color: Colors.white,
                      child: const Center(
                        child: Text(
                          'Expansion Item 2',
                          style: TextStyle(fontSize: 35),
                        ),
                      ),
                    ),
                    Container(
                      color: Colors.white,
                      child: const Center(
                        child: Text('Files', style: TextStyle(fontSize: 35)),
                      ),
                    ),
                    Container(
                      color: Colors.white,
                      child: const Center(
                        child: Text('Download', style: TextStyle(fontSize: 35)),
                      ),
                    ),
                    const SizedBox.shrink(),
                    Container(
                      color: Colors.white,
                      child: const Center(
                        child: Text('Settings', style: TextStyle(fontSize: 35)),
                      ),
                    ),
                  ],
                )
                : const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
