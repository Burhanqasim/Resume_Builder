import 'dart:io';
import 'dart:math';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart' show rootBundle;
import 'package:printing/printing.dart';
const PdfColor green = PdfColor.fromInt(0xff9ce5d0);
const PdfColor lightGreen  = PdfColor.fromInt(0xffcdf1e7);

const sep = 120.0;

Future<File?> generateResume(PdfPageFormat format,{
  required String name,
  required String email,
  required String jobTitle,
  required String address,
  required String phoneNumber,
  required String website,
  required String profileImagePath,
  required List<Map<String, String>> workExperience,
  required List<Map<String, String>> educationList,
  required List<Map<String, dynamic>> skills,
  required String dateOfBirth,
  required String gender,
  required List<String> interest}) async{
  final doc = pw.Document(title: "My Resume", author: name);
  final profileImage = pw.MemoryImage((await rootBundle.load(profileImagePath)).buffer.asUint8List());
  final pageTheme = await _myPageTheme(format);

  doc.addPage(
    pw.MultiPage(
        pageTheme: pageTheme,
        build: (Context) => [
      pw.Partitions(children: [
        pw.Partition(child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              padding: pw.EdgeInsets.only(left: 50, bottom: 20),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(name, textScaleFactor: 2,style: pw.Theme.of(Context).defaultTextStyle.copyWith(
                    fontWeight: pw.FontWeight.bold
                  )),
                  pw.SizedBox(height: 10),
                  pw.Text(jobTitle, textScaleFactor: 1.2,style: pw.Theme.of(Context).defaultTextStyle.copyWith(
                      fontWeight: pw.FontWeight.bold,
                    color: green,
                  )),
                  pw.SizedBox(height: 10),
                  pw.Text("Date of Birth: $dateOfBirth"),
                  pw.Text("Gender : $gender"),
                  pw.SizedBox(height: 10),
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(address),
                        ]
                      ),
                      pw.Column(
                        children: [
                          pw.Text(phoneNumber),
                          _UrlText(email, "mailto:$email"),
                          _UrlText(website, "https://nexusberry.com"),
                        ],
                      ),
                    ]
                  ),
                ]
              )
            ),
            _Category(title: "Interests"),
            for(var interest in interest)
              pw.Text("-$interest"),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _Category(title: "Work Experiences"),
                    for(var work in workExperience)
                      _Block(title: work["jobTitle"] ?? "",
                          description: work["description"] ?? "")
                  ],
                ))
              ]
            ),
            _Category(title: "Education"),
            for(var edu in educationList)
              _Block(title: edu["degree"] ?? "", description: "${edu["descrioption"] ?? ""} \n Level: ${edu["educationlevel"] ?? "Unknwon"}")
          ]
        )),
       pw.Partition(
         width: sep,
           child: pw.Column(
         children: [
           pw.Container(
             height: pageTheme.pageFormat.availableHeight,
             child: pw.Column(
               crossAxisAlignment: pw.CrossAxisAlignment.center,
               mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
               children: [
                 pw.ClipOval(
                   child: pw.Container(
                     width: 100,
                     height: 100,
                     color: lightGreen,
                     child: pw.Image(profileImage)
                   )
                 ),
                 pw.Column(
                   crossAxisAlignment: pw.CrossAxisAlignment.start,
                   children: [
                     _Category(title: "Skills"),
                     for(var skill in skills)
                       _Percentage(title: pw.Text(skill["title"]), size: 60, value: skill["proficiency"])
                   ]),
                 pw.BarcodeWidget(
                     data: "https://nexusberry.com",
                     height: 60,
                     width: 60,
                     barcode: pw.Barcode.qrCode(),
                   drawText: false,
                 ),
               ]
             ),
           ),

         ]
       ))
      ]),
    ]),
  );
  final outputDirectory = await getApplicationDocumentsDirectory();
  final file = File("${outputDirectory.path}/resume.pdf");
  await file.writeAsBytes(await doc.save());
  return file;
}

class _Percentage extends pw.StatelessWidget{
  _Percentage({required this.title, required this.size, required this.value});
  final double size;
  final double value;
  final pw.Widget title;

  @override
  pw.Widget build(pw.Context context) {
    return pw.Column(
      children: [
        pw.Container(
          height: size,
          width: size,
          child: pw.Stack(
            children: [
              pw.Center(
                child: pw.Text("${(value*100).round()}%"),
              ),
              pw.CircularProgressIndicator(
                  value: value,
                backgroundColor: PdfColors.grey300,
                color: green,
                strokeWidth: 5,
              ),
            ]
          )
        ),
        title
      ]
    );
  }

}


class _Block extends pw.StatelessWidget{
  _Block({required this.title, required this.description});
  final String title;
  final String description;
  @override
  pw.Widget build(pw.Context context) {
    // TODO: implement build
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          children: [
            pw.Container(
              width: 6,
              height: 6,
              margin: const pw.EdgeInsets.only(top: 5.5, left: 2, right: 5),
              decoration: pw.BoxDecoration(
                color: green,
                shape: pw.BoxShape.circle
              ),
            ),
            pw.Text(title,
                style: pw.Theme.of(context).defaultTextStyle.copyWith(
                  fontWeight: pw.FontWeight.bold
                )),
          ]
        ),
        pw.Container(
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              left: pw.BorderSide(
                color: green,
                width: 2,
              ),
            )
          ),
          margin: const pw.EdgeInsets.only(left: 5),
          padding: const pw.EdgeInsets.only(left: 5,top: 5),
          child: pw.Text(description),
        ),
      ]
    );
  }

}

class _Category extends pw.StatelessWidget{
  _Category({required this.title});
  final String title;

  @override
  pw.Widget build(pw.Context context) {
   return pw.Container(
     decoration: const pw.BoxDecoration(
      color: lightGreen,
      borderRadius: pw.BorderRadius.all(pw.Radius.circular(6)),
     ),
     margin: const pw.EdgeInsets.only(bottom: 10, top: 20),
     padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
     child: pw.Text(title, textScaleFactor: 1.5),
   );
  }

}

Future<pw.PageTheme> _myPageTheme(PdfPageFormat format)async {
  final bgshape = await rootBundle.loadString("assets/resume.png");
  format = format.applyMargin(
      left: 2.0 *PdfPageFormat.cm,
      top: 4.0 * PdfPageFormat.cm,
      right: 2.0* PdfPageFormat.cm,
      bottom: 2.0 * PdfPageFormat.cm);
  return pw.PageTheme(
    pageFormat: format,
    theme: pw.ThemeData.withFont(
      base: await PdfGoogleFonts.openSansRegular(),
      bold: await PdfGoogleFonts.openSansBold(),
      icons: await PdfGoogleFonts.materialIcons(),
    ),
    buildBackground: (pw.Context context) {
      return pw.FullPage(
        ignoreMargins : true,
        child: pw.Stack(
          children: [
            pw.Positioned(
              top: 0,
                left: 0,
                child: pw.SvgImage(svg: bgshape)),
            pw.Positioned(
                bottom: 0,
                right: 0,
                child: pw.Transform.rotate(
                  angle: pi,
                  child: pw.SvgImage(svg: bgshape)
                ))
          ]
        )
      );
    },
  );
}

class _UrlText extends pw.StatelessWidget{
  _UrlText(this.text, this.url);
  final String text;
  final String url;
  @override
  pw.Widget build(pw.Context context) {
    return pw.UrlLink(
      child: pw.Text(text, style: const pw.TextStyle(
          decoration: pw.TextDecoration.underline,
        color: PdfColors.blue,
      )
    ),
        destination: url);
  }
}




