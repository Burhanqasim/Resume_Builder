import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:pdf/pdf.dart';
import 'package:resume_builder/custom_widget/app_text_field.dart';
import 'package:resume_builder/resume/resume_pdf.dart';

class MultistepFrom extends StatefulWidget {
  const MultistepFrom({super.key});

  @override
  State<MultistepFrom> createState() => _MultistepFromState();
}

class _MultistepFromState extends State<MultistepFrom> {
  int _currentStep = 0;

  bool isGenerating = false;
  final _formKey = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];

  final List<bool> _completedSteps = [false, false, false, false];
  // Personal Information
  String name = "";
  String jobTitle = "";
  String adress = "";
  String email = "";
  String website = "";
  String phoneNumber = "";
  String profileImagePath = "assets/images/facebook.png";
  DateTime? dateOfBirth;
  String? gender;

  // Work Experience , Education , Skills
  List<Map<String, String>> workExperience = [];
  List<Map<String, String>> educationList = [];
  List<Map<String,dynamic>> skills = [];
  List<String> selectedInterests = [];

  // Temporary variables for Step Inputs
  String tempJobtitle = "";
  String tempCompany = "";
  String tempJobDescription = "";
  String tempDegree = "";
  String tempInstitution = "";
  String tempEducationDescription = "";
  String educationLevel = "";
  String tempSkill = "";
  double tempProficiency = 0.7;

  void _onStepContinue(){
   final isValid = _formKey[_currentStep].currentState?.validate() ?? false;
   if(isValid){
     _formKey[_currentStep].currentState?.save();
     if(_currentStep == 1){
       workExperience.add({
         "jobTitle": tempJobtitle,
         "company" : tempCompany,
         "description":tempJobDescription
       });
       tempJobtitle = "";
       tempCompany = "";
       tempJobDescription = "";
     } else if (_currentStep == 2){
       educationList.add({
         "degree": tempDegree,
         "institution": tempInstitution,
         "description": tempEducationDescription,
         "educationlevel": educationLevel ?? "Unknown",
       });
       tempDegree = "";
       tempInstitution = "";
       tempEducationDescription = "";
       educationLevel = '';
     }
     else if(_currentStep==3){
       skills.add({
         "skills": tempSkill,
         "proficiency":tempProficiency,
       });
       tempSkill = "";
       tempProficiency = 0.5;
     }
     setState(() {
       _completedSteps[_currentStep] = true;
       if(_currentStep < 3){
         _currentStep+=1;
       }
       else{
         // we are on the last step
         _generateResumePdf();

       }
     });
   }
  }

  void _onStepCancel(){
   if(_currentStep>0){
     setState(() {
       _currentStep-=1;
     });
   }
  }

  Future<void> _generateResumePdf() async {
    setState(() {
      isGenerating = true;
    });

    try {
      final file = await generateResume(
        PdfPageFormat.letter,
        name: name,
        email: email,
        jobTitle: jobTitle,
        address : adress,
        phoneNumber: phoneNumber,
        profileImagePath: profileImagePath,
        workExperience: workExperience,
        educationList: educationList,
        skills: skills,
        dateOfBirth:dateOfBirth != null ? "${dateOfBirth!.day}/${dateOfBirth!.month}/${dateOfBirth!.year}" : "Not Provided",
        gender: gender ?? "Not Specified",
        interest: selectedInterests,
        website: website,
      );
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Resume Generated Successfully")));
      await OpenFile.open(file?.path);

    } catch(e){
      print("error: $e");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Resume Not Generated")));
    }
    finally {
      setState(() {
        isGenerating = false;
      });
    }
  }




  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height:140,
                      decoration : const BoxDecoration(
                        borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(65),
                        ),
                        gradient: LinearGradient(colors: [Color(0xFF003366), Colors.blue],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter
                        ),
                    ),
                    ),
                    const Positioned(
                      bottom: -50,
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 45,
                            backgroundImage: AssetImage(
                              "assets/images/facebook.png",
                            ),
                          ),
                        )
                    ),
                  ],
                ),
                const SizedBox(height: 50,),
                Stepper(
                  currentStep: _currentStep,
                    type: StepperType.vertical,
                    onStepCancel: _onStepCancel,
                    onStepContinue: _onStepContinue,
                    steps: [
                  Step(
                   isActive: _currentStep >=0,
                    state: _completedSteps[0] ? StepState.complete: StepState.indexed,
                    // isActive: true,
                    title: Text("Personal Information"),
                      content: Form(
                        key: _formKey[0],
                        child: Column(
                          children: [
                            AppTextFormField(
                              hintText: "Full Name",
                              prefixIcon: Icons.person,
                              validator: (value)=> value == null || value.isEmpty
                                  ? "Required": null,
                                onSaved: (value) => name = value ?? "",
                            ),
                            AppTextFormField(
                              hintText: "Job Title",
                              prefixIcon: Icons.work,
                              validator: (value)=> value == null || value.isEmpty
                                  ? "Required": null,
                              onSaved: (value) => jobTitle = value ?? "",
                            ),
                            AppTextFormField(
                              hintText: "Addres",
                              prefixIcon: Icons.home,
                              keyboardType: TextInputType.multiline,
                              maxLines: 3,
                              validator: (value)=> value == null || value.isEmpty
                                  ? "Required": null,
                              onSaved: (value) => adress = value ?? "",
                            ),

                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Date of Birth",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF003366),
                                  ),
                                ),
                                SizedBox(height: 8,),
                                GestureDetector(
                                  onTap: () async {
                                    DateTime? pickDate = await showDatePicker(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime(1950),
                                        lastDate: DateTime.now());
                                    if (pickDate!=null){
                                      setState(() {
                                        dateOfBirth = pickDate;
                                      });
                                    }
                                },
                                  child: Card(
                                    color: Color(0xFF003366),
                                    elevation: 2,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(Icons.calendar_month, color: Colors.white,),
                                              SizedBox(width: 10,),
                                              Text(
                                              dateOfBirth == null ? "Select Date" :
                                                  "${dateOfBirth!.day}/${dateOfBirth!.month}/${dateOfBirth!.year}"
                                              ,style: TextStyle(color: Colors.white),),
                                            ],
                                          ),
                                          Icon(Icons.edit, color: Colors.white),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16,),
                            Row(
                              children: [
                                Text("Gender", style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF003366),
                                ),
                                ),
                              ],
                            ),
                            ListTile(
                              title: Text("Male"),
                              leading: Radio(
                                value: "Male",
                                groupValue: gender,
                                onChanged: (value){
                                  setState(() {
                                    gender = value;
                                  });
                                },
                              ),
                            ),
                            ListTile(
                              title : Text("Female"),
                              leading: Radio(
                                value: "Female",
                                groupValue: gender,
                                onChanged: (value){
                                  setState(() {
                                    gender = value;
                                  });
                                },
                              ),
                            ),
                            AppTextFormField(
                              hintText: "Phone Number",
                              prefixIcon: Icons.phone,
                              validator: (value)=> value == null || value.isEmpty
                                  ? "Required": null,
                              onSaved: (value) => phoneNumber = value ?? "",
                            ),
                            AppTextFormField(
                              hintText: "Website",
                              prefixIcon: Icons.web,
                              validator: (value)=> value == null || value.isEmpty
                                  ? "Required": null,
                              onSaved: (value) => website = value ?? "",
                            ),
                          ],
                        ),
                      ),
                  ),
                      Step(
                        isActive: _currentStep>=1,
                          state: _completedSteps[1]? StepState.complete: StepState.indexed,
                          title:
                          Text("Work Experiencne"),
                          content: Form(
                            key: _formKey[1],
                            child: Column(
                              children: [
                                AppTextFormField(
                                    hintText: "Job Title",
                                  prefixIcon: Icons.work,
                                  validator: (value) =>
                                  value == null || value.isEmpty ? "Required" : null,
                                  onSaved: (value) => tempJobtitle = value ?? "",
                                ),
                                AppTextFormField(
                                    hintText: "Company",
                                  prefixIcon: Icons.business,
                                  validator: (value) =>
                                  value == null || value.isEmpty ? "Required": null,
                                  onSaved: (value) => tempCompany = value ?? "",
                                ),
                                AppTextFormField(
                                  hintText: "Job Description",
                                  prefixIcon: Icons.description,
                                  validator: (value) =>
                                  value == null || value.isEmpty ? "Required" : null,
                                  onSaved: (value) =>  tempJobDescription = value ?? "",
                                ),
                              ],
                            ),
                          ),
                      ),
                      Step(
                        isActive: _currentStep>=2,
                        state: _completedSteps[2] ? StepState.complete: StepState.indexed,
                        title: Text("Education"),
                        content: Form(
                          key: _formKey[2],
                          child: Column(
                            children: [
                              AppTextFormField(
                                hintText: "Degree",
                                prefixIcon: Icons.cast_for_education,
                                validator: (value) =>
                                value == null || value.isEmpty ? "Required" : null,
                                onSaved: (value) => tempDegree = value ?? "",
                              ),
                              AppTextFormField(
                                hintText: "Institute",
                                prefixIcon: Icons.history_edu,
                                validator: (value) =>
                                value == null || value.isEmpty ? "Required": null,
                                onSaved: (value) => tempInstitution = value ?? "",
                              ),
                              AppTextFormField(
                                hintText: "Education Description",
                                prefixIcon: Icons.description,
                                validator: (value) =>
                                value == null || value.isEmpty ? "Required" : null,
                                onSaved: (value) =>  tempEducationDescription = value ?? "",
                              ),
                              SizedBox(height: 16,),
                              DropdownButtonFormField<String>(
                                decoration: InputDecoration(
                                  labelText: "Education",
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                  items: ["UnderGraduate", "Graduate", "PHD"]
                                      .map((level) => DropdownMenuItem(
                                          value: level, child: Text(level),
                                        )).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      educationLevel = value!;
                                    });
                                  },
                              ),
                            ],
                          ),
                        ),
                      ),
                      Step(
                        isActive: _currentStep>=3,
                        state: _completedSteps[3] ? StepState.complete: StepState.indexed,
                        title: Text("Skills") ,
                        content: Form(
                          key: _formKey[3],
                          child: Column(
                          children: [
                            AppTextFormField(
                              hintText: "Skill Name",
                              prefixIcon: Icons.description,
                              validator: (value) =>
                              value == null || value.isEmpty ? "Required": null,
                              onSaved: (value) => tempSkill = value ?? "",
                            ),
                            Slider(
                                value: tempProficiency,
                                min: 0,
                                max : 1,
                                divisions: 10,
                                label: "${(tempProficiency * 100).round()}",
                                onChanged: (value){
                              setState(() {
                                tempProficiency = value;
                              });
                            }),
                            Column(
                              children: [
                                const Text("Field of Interest",
                                style : TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF003366)
                                ),),
                                CheckboxListTile(
                                  title:  const Text("Technology"),
                                    value: selectedInterests.contains("Technology"),
                                    onChanged: (value){
                                    setState(() {
                                      if(value== true){
                                        selectedInterests.add("Technology");
                                      } else {
                                        selectedInterests.remove("Technology");
                                      }
                                    });
                                    },),
                                CheckboxListTile(
                                  title:  const Text("Sports"),
                                  value: selectedInterests.contains("Sports"),
                                  onChanged: (value){
                                    setState(() {
                                      if(value== true){
                                        selectedInterests.add("Sports");
                                      } else {
                                        selectedInterests.remove("Sports");
                                      }
                                    });
                                  },),
                                CheckboxListTile(
                                  title:  const Text("Art"),
                                  value: selectedInterests.contains("Art"),
                                  onChanged: (value){
                                    setState(() {
                                      if(value== true){
                                        selectedInterests.add("Art");
                                      } else {
                                        selectedInterests.remove("Art");
                                      }
                                    });
                                  },)
                              ],
                            )
                          ],
                          ),
                        ),
                      ),
                ]),
              ],
            ),
          ),
        ),
        if(isGenerating)
          Positioned.fill(child: Container(
            color: Colors.black.withValues(alpha: 0.5),
            child: Center(
              child: CircularProgressIndicator(),
            ),
          ))
      ],
    );

  }
}
