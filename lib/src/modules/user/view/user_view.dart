import 'package:go_router/go_router.dart';
import '/src/src.dart';

class UserView extends ConsumerStatefulWidget {
  const UserView({super.key});

  @override
  ConsumerState<UserView> createState() => _UserViewState();
}

class _UserViewState extends ConsumerState<UserView> {
  bool isLoaded = false;
  UserModel? user;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init();
    });
  }

  _init() async {
    isLoaded = false;
    user = await ref.read(userProviderController);
    if (mounted) {
      isLoaded = true;
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    user = ref.watch(userProviderController);
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body:
            isLoaded
                ? Padding(
                  padding: EdgeInsets.all(12),
                  child: Container(
                    width: context.width(),
                    margin: EdgeInsets.all(15),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: BoxBorder.all(color: Colors.grey),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.start,
                      spacing: 10,
                      children: [
                        user!.avatarUrl?.isEmpty == true
                            ? CircleAvatar(
                              radius: 30,
                              backgroundColor: Colors.grey,
                              child: Icon(Icons.person, color: Colors.white),
                            )
                            : Container(
                              height: 60,
                              width: 60,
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

                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 10,
                                children: [
                                  Text(
                                    "Name ",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    "Mobile No ",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    "Email ",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 10,
                                children: [
                                  Text(
                                    ": ${user!.name}",
                                    style: TextStyle(
                                      // fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    user!.mobileNo?.isEmpty == true
                                        ? ": No Data Added"
                                        : ": ${user!.mobileNo}",
                                    style:
                                        user!.mobileNo?.isEmpty == true
                                            ? TextStyle(
                                              color: Colors.grey,
                                              fontStyle: FontStyle.italic,
                                            )
                                            : TextStyle(fontSize: 15),
                                  ),
                                  Text(
                                    ": ${user!.email}",
                                    style: TextStyle(
                                      // fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        AppButton(
                          padding: EdgeInsets.all(3),
                          text: "Edit",
                          textStyle: TextStyle(color: Colors.white),
                          color: AppColorConstants.canvasColor,
                          onTap: () => context.push('/user-edit'),
                        ),
                      ],
                    ),
                  ),
                )
                : Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
