import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool obscuringTextStatus = true;
  TextEditingController emailcontroller = TextEditingController();
  TextEditingController passwordcontroller = TextEditingController();
  GlobalKey<FormState> _formKey = GlobalKey();

  // disposing controller
  @override
  void dispose() {
    emailcontroller.dispose();
    passwordcontroller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrange.shade800,
        title:Center(child: Text("Text Field", style: TextStyle(color: Colors.white))),
      ),
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              TextFormField(
                // onChanged: (value){
                //   print(value.toUpperCase());
                // },
                // validator returns null input okey
                // validator returns string some error find in the code
                validator: (value) {
                  if(value == null || value.isEmpty){
                    return "This field is required";
                  } else{
                    return null;
                  }
                },
                keyboardType: TextInputType.emailAddress,
                controller: emailcontroller,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.blue.shade100,
                  labelText: "Email",
                  hintText: "Enter Email",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              SizedBox(height: 10),
              TextFormField(
                validator: (value) {
                  if(value == null || value.isEmpty){
                    return "This field is required";
                  } else{
                    return null;
                  }
                },
                keyboardType: TextInputType.visiblePassword,
                controller: passwordcontroller,
                decoration: InputDecoration(
                  labelText: "Password",
                  hintText: "Enter Password",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                    prefixIcon: Icon(Icons.password),
                    suffixIcon: IconButton(onPressed: (){
                      setState(() {
                        obscuringTextStatus = !obscuringTextStatus;
                      });
                    }, icon: Icon(obscuringTextStatus ? Icons.visibility_off : Icons.visibility)),
                ),
                obscureText: obscuringTextStatus,
                obscuringCharacter: "*",
              ),
              SizedBox(height: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(MediaQuery.sizeOf(context).width/2, 50),
                  backgroundColor: Colors.deepOrange.shade800,
                  shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
              ),
              ),
                  onPressed: (){
                  if(_formKey.currentState!.validate()){
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Form Submitted"),));
                  }
                  print("""
                  Email : ${emailcontroller.text}
                  Password : ${passwordcontroller.text}
                  """);
                  emailcontroller.clear();
                  passwordcontroller.clear();
                  }, child: Text("Submit", style: TextStyle(color: Colors.white),),

              ),
            ],
          ),
        ),
      ),
    );
  }
}
