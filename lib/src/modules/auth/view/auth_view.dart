import 'package:flutter/services.dart';
import '/src/src.dart';

class AuthendicationView extends ConsumerStatefulWidget {
  const AuthendicationView({super.key});

  @override
  ConsumerState<AuthendicationView> createState() => _AuthendicationViewState();
}

class _AuthendicationViewState extends ConsumerState<AuthendicationView>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final formKey = GlobalKey<FormState>();

  late TabController _tabController;
  TextEditingController namecontroller = TextEditingController();
  TextEditingController mobileNoController = TextEditingController();
  TextEditingController emailcontroller = TextEditingController();
  TextEditingController passwordcontroller = TextEditingController();
  TextEditingController confirmPasswordcontroller = TextEditingController();
  List<Tab> myTabs = [Tab(text: "Login"), Tab(text: "Sign Up")];
  int _selectedIndex = 0;
  bool _passwordVisible = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      vsync: this,
      length: myTabs.length,
      initialIndex: _selectedIndex,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    emailcontroller.dispose();
    passwordcontroller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(10),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.grey),
            color: Colors.white,
          ),
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.only(top: 10),
                padding: EdgeInsets.symmetric(horizontal: 20),
                height: 350,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade300,
                      spreadRadius: 2,
                      blurRadius: 7,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: 10,
                    children: [
                      Text(
                        "Room Mates",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                      Image.asset(
                        height: 200,
                        width: 200,
                        "assets/images/Room_Image.png",
                      ),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: TabBar(
                          controller: _tabController,
                          physics: const NeverScrollableScrollPhysics(),
                          dividerColor: Colors.transparent,
                          tabs: myTabs,
                          isScrollable: false,
                          labelColor: Colors.black,
                          unselectedLabelColor: Colors.black,
                          indicatorColor: Colors.black,
                          indicatorSize: TabBarIndicatorSize.tab,
                          onTap: (int index) {
                            if (!mounted) return;
                            _selectedIndex = index;
                            emailcontroller.text = "";
                            passwordcontroller.text = "";
                            setState(() {});
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Form(
                          key: formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 10,
                            children: [
                              10.height,
                              AppTextField(
                                textFieldType: TextFieldType.EMAIL,
                                controller: emailcontroller,
                                decoration: InputDecoration(
                                  label: Text("Email"),
                                  prefixIcon: Icon(
                                    Icons.email_outlined,
                                    color: Colors.black,
                                  ),
                                ),
                                validator: (value) {
                                  if (value!.isEmptyOrNull) {
                                    return null;
                                  }
                                  if (!RegExp(
                                    r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
                                  ).hasMatch(value)) {
                                    return "Invalid E-mail";
                                  }
                                  return null;
                                },
                              ),
                              AppTextField(
                                textFieldType: TextFieldType.PASSWORD,
                                controller: passwordcontroller,
                                obscureText: _passwordVisible,
                                decoration: InputDecoration(
                                  label: Text("Password"),
                                  prefixIcon: Icon(
                                    Icons.lock_outline,
                                    color: Colors.black,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _passwordVisible
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _passwordVisible = !_passwordVisible;
                                      });
                                    },
                                  ),
                                ),
                                validator: (value) {
                                  if (value.isEmptyOrNull) {
                                    return "Invalid Password";
                                  }
                                  return null;
                                },
                              ),

                              // TextButton(
                              //   onPressed: () {},
                              //   child: Text("Forgot Password ?"),
                              // ),
                              AppButton(
                                width: context.width(),
                                height: 50,
                                text: "Login",
                                textStyle: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                                shapeBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.transparent,
                                  ),
                                ),
                                splashColor: Colors.grey,
                                color: AppColorConstants.canvasColor,
                                onTap: () async {
                                  if (formKey.currentState!.validate()) {
                                    var res = await ref
                                        .read(authControllerProvider.notifier)
                                        .login(
                                          email: emailcontroller.text.trim(),
                                          password:
                                              passwordcontroller.text.trim(),
                                        );
                                    if (res == true) {
                                      toast("Login successful ✅");
                                    }
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 10,
                            children: [
                              10.height,
                              AppTextField(
                                textFieldType: TextFieldType.NAME,
                                controller: namecontroller,
                                decoration: InputDecoration(
                                  label: Text("Name"),
                                  prefixIcon: Icon(
                                    Icons.email_outlined,
                                    color: Colors.black,
                                  ),
                                ),
                                validator: (value) {
                                  if (value!.isEmptyOrNull) {
                                    return "Name is Required";
                                  }
                                  return null;
                                },
                              ),
                              AppTextField(
                                textFieldType: TextFieldType.NUMBER,
                                controller: mobileNoController,
                                decoration: InputDecoration(
                                  label: Text("Mobile Number"),
                                  prefixIcon: Icon(
                                    Icons.email_outlined,
                                    color: Colors.black,
                                  ),
                                ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'^[0-9\-]*$'),
                                  ),
                                ],
                                validator: (value) {
                                  if (value?.isNotEmpty == true) {
                                    if (value!.length != 10) {
                                      return "Invalid Mobile No";
                                    }
                                  }
                                  return null;
                                },
                              ),

                              AppTextField(
                                textFieldType: TextFieldType.EMAIL,
                                controller: emailcontroller,

                                decoration: InputDecoration(
                                  label: Text("Email"),
                                  prefixIcon: Icon(
                                    Icons.email_outlined,
                                    color: Colors.black,
                                  ),
                                ),
                                validator: (value) {
                                  if (value!.isEmptyOrNull) {
                                    return null;
                                  }
                                  if (!RegExp(
                                    r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
                                  ).hasMatch(value)) {
                                    return "Invalid E-mail";
                                  }
                                  return null;
                                },
                              ),
                              AppTextField(
                                textFieldType: TextFieldType.PASSWORD,
                                controller: passwordcontroller,
                                obscureText: _passwordVisible,
                                decoration: InputDecoration(
                                  label: Text("Password"),
                                  prefixIcon: Icon(
                                    Icons.lock_outline,
                                    color: Colors.black,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _passwordVisible
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _passwordVisible = !_passwordVisible;
                                      });
                                    },
                                  ),
                                ),
                                validator: (value) {
                                  if (value!.isEmpty == true) {
                                    return "Password is Required";
                                  }
                                  return null;
                                },
                              ),
                              AppTextField(
                                textFieldType: TextFieldType.PASSWORD,
                                controller: confirmPasswordcontroller,
                                obscureText: _passwordVisible,
                                validator: (value) {
                                  if (value != passwordcontroller.text) {
                                    return "Password Doesn't Match";
                                  }
                                  return null;
                                },
                                decoration: InputDecoration(
                                  label: Text("Confirm Password"),
                                  prefixIcon: Icon(
                                    Icons.lock_outline,
                                    color: Colors.black,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _passwordVisible
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _passwordVisible = !_passwordVisible;
                                      });
                                    },
                                  ),
                                ),
                              ),
                              AppButton(
                                width: context.width(),
                                height: 50,
                                text: "Sing Up",
                                textStyle: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                                shapeBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.transparent,
                                  ),
                                ),
                                splashColor: Colors.grey,
                                color: AppColorConstants.accentCanvasColor,
                                onTap: () async {
                                  if (_formKey.currentState!.validate()) {
                                    bool res = await ref
                                        .read(authControllerProvider.notifier)
                                        .register(
                                          email: emailcontroller.text.trim(),
                                          password:
                                              passwordcontroller.text.trim(),

                                          userModel: UserModel(
                                            name: namecontroller.text.trim(),
                                            email: emailcontroller.text.trim(),
                                            mobileNo:
                                                mobileNoController.text.trim(),
                                            userType: UserType.user,
                                            createdAt: DateTime.now(),
                                            updatedAt: DateTime.now(),
                                          ),
                                        );
                                    if (res == true) {
                                      toast("Registration successful ✅");
                                    }
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
