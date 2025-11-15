import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '/src/src.dart';

class EditUserView extends ConsumerStatefulWidget {
  const EditUserView({super.key});

  @override
  ConsumerState<EditUserView> createState() => _EditUserViewState();
}

class _EditUserViewState extends ConsumerState<EditUserView> {
  final formKey = GlobalKey<FormState>();
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController mobileNoController = TextEditingController();
  // String? imageUrl;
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
    nameController.text = user?.name.isNotEmpty == true ? user!.name : "";
    mobileNoController.text =
        user?.mobileNo?.isNotEmpty == true ? user!.mobileNo! : "";
    emailController.text = user?.email.isNotEmpty == true ? user!.email : "";
    // if (user?.avatarUrl?.isNotEmpty == true) {
    //   imageUrl = user!.avatarUrl;
    // }
    if (mounted) {
      isLoaded = true;
      setState(() {});
    }
  }

  Future<XFile?> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    return image;
  }

  @override
  Widget build(BuildContext context) {
    user = ref.watch(userProviderController);
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: AppColorConstants.canvasColor,
          title: Text(
            "Edit Profile",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              context.go('/');
            },
          ),
        ),
        body: Padding(
          padding: EdgeInsets.all(15),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                10.height,
                Center(
                  child: Stack(
                    children: [
                      if (user?.avatarUrl?.isNotEmpty == true)
                        CircleAvatar(
                          radius: 45,
                          backgroundColor: Colors.grey.shade200,
                          child: CircleAvatar(
                            radius: 70,
                            backgroundImage: NetworkImage(user!.avatarUrl!),
                          ),
                        )
                      else
                        CircleAvatar(
                          radius: 45,
                          backgroundColor: Colors.grey.shade200,
                          child: CircleAvatar(
                            radius: 70,
                            child: Icon(Icons.person, color: Colors.white),
                          ),
                        ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.white, // Example background color
                            shape: BoxShape.circle,
                          ),
                          child: InkWell(
                            onLongPress: () async {
                              await _updateAvatarDialog();
                            },
                            child: Container(
                              padding: EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade400,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.add_a_photo,
                                color: Colors.black,
                                size: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                20.height,
                Text(
                  "Name",
                  style: TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                ).paddingLeft(18),
                5.height,
                TextFormField(
                  controller: nameController,
                  decoration: InputDecoration(
                    hintText: 'Enter your Name',
                    contentPadding: const EdgeInsets.all(15),
                    border: OutlineInputBorder(
                      // This sets the default border
                      borderRadius: BorderRadius.circular(
                        20.0,
                      ), // Rounded corners
                    ),
                  ),
                ),
                15.height,
                Text(
                  "E-Mail",
                  style: TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                ).paddingLeft(18),
                5.height,
                TextFormField(
                  controller: emailController,
                  decoration: InputDecoration(
                    hintText: 'E- Mail',
                    contentPadding: const EdgeInsets.all(15),
                    border: OutlineInputBorder(
                      // This sets the default border
                      borderRadius: BorderRadius.circular(
                        20.0,
                      ), // Rounded corners
                    ),
                  ),
                ),
                15.height,
                Text(
                  "Mobile-No",
                  style: TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                ).paddingLeft(18),
                5.height,
                TextFormField(
                  controller: mobileNoController,
                  decoration: InputDecoration(
                    hintText: 'Enter your Mobile No',
                    contentPadding: const EdgeInsets.all(15),
                    border: OutlineInputBorder(
                      // This sets the default border
                      borderRadius: BorderRadius.circular(
                        20.0,
                      ), // Rounded corners
                    ),
                  ),
                ),

                20.height,
                Center(
                  child: AppButton(
                    width: context.width(),
                    height: 50,
                    text: "Update",
                    textStyle: TextStyle(color: Colors.white),
                    color: AppColorConstants.canvasColor,
                    onTap: () async {
                      UserModel updateUser = user!.copyWith(
                        name: nameController.text,
                        email: emailController.text,
                        mobileNo: mobileNoController.text,
                        updatedAt: DateTime.now(),
                      );
                      var res = await ref
                          .read(userProviderController.notifier)
                          .updateUserData(updatedUser: updateUser);
                      if (res == true && mounted) {
                        context.go('/');
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _updateAvatarDialog() {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text("Update Profile"),
                onTap: () async {
                  GoRouterHelper(context).pop();
                  log("111");
                  var image = await pickImage();
                  if (image != null) {
                    log("image : $image");
                    await ref
                        .read(userProviderController.notifier)
                        .uploadImage(image);
                  }
                  setState(() {});
                },
              ),
              ListTile(
                title: Text("Remove Profile"),
                onTap: () {
                  GoRouterHelper(context).pop();
                  ref.read(userProviderController.notifier).removeAvatar();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
