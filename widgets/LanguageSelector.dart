import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../constants.dart';

class LanguageSelector extends StatefulWidget {
  const LanguageSelector({super.key});

  @override
  _LanguageSelectorState createState() => _LanguageSelectorState();
}

class _LanguageSelectorState extends State<LanguageSelector> {
  late List<String> languages;
  String selectedLang = "";
  String? langCode;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    languages = [
      "English",
      "Spanish",
      "Hebrew",
      "Arabic",
      "Portuguese",
      "German"
    ];
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textColor = cs.onSurface;
    final bgColor = cs.surface;

    langCode = Locales.currentLocale(context)!.languageCode;
    if (langCode == "en") {
      selectedLang = languages[0];
    } else if (langCode == "es") {
      selectedLang = languages[1];
    } else if (langCode == "he") {
      selectedLang = languages[2];
    } else if (langCode == "ar") {
      selectedLang = languages[3];
    } else if (langCode == "pt") {
      selectedLang = languages[4];
    } else if (langCode == "de") {
      selectedLang = languages[5];
    } else {
      selectedLang = languages[0];
    }
    return Row(
      children: [
        DropdownButton(
          dropdownColor: bgColor,
          isDense: true,
          borderRadius: roundedRadiusBy15,
          elevation: 5,
          icon: Icon(
            Icons.arrow_drop_down,
            color: textColor,
          ),
          items: languages.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: TextStyle(color: textColor),
              ),
            );
          }).toList(),
          value: selectedLang,
          hint: Text(
            "Language",
            style: textMediumStyle.copyWith(fontWeight: FontWeight.w400),
          ),
          onChanged: (String? newValue) async {
            String localeText = "en";
            switch (newValue) {
              case "Spanish":
                localeText = "es";
                break;
              case "Hebrew":
                localeText = "he";
                break;
              case "Arabic":
                localeText = "ar";
                break;
              case "Portuguese":
                localeText = "pt";
                break;
              case "German":
                localeText = "de";
                break;
            }
            await Locales.change(context, localeText);
            // Navigator.pushAndRemoveUntil(context, CupertinoPageRoute(builder: (_) => SplashScreen()),(route) =>false);
          },
        ),
      ],
    );
  }
}
