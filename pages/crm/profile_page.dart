import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';

import '../../constants.dart';
import '../../global/global_data.dart';
import '../../models/user.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    User user = Provider.of<GlobalData>(context,listen: false).signedUser;
    return Scaffold(
      appBar: AppBar(
        title: const LocaleText("Profile"),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30))
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 64.0,
                  backgroundImage: AssetImage('assets/images/profile.png'),
                ),
                const SizedBox(height: 16.0),
                Text(
                  user.username ??"",
                  style: textLargeStyle.copyWith(color: kBlackColor)
                ),
                const SizedBox(height: 8.0),
                Text(
                  user.phone ?? "",
                  style: textNormalBlackStyle
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              padding: EdgeInsets.all(32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  sizedBox10,
                  Row(
                    children: [
                      const LocaleText("City address"),
                      const Text(": "),
                      Text(
                        "",
                        style:textNormalBlackStyle,

                      ),
                    ],
                  ),

                  const SizedBox(height: 10.0),
                  Row(
                    children: [
                      const LocaleText("State address"),
                      const Text(": "),
                      Text(
                        "",
                        style:textNormalBlackStyle,
                      ),
                    ],
                  ),
                  sizedBox50,
                  LocaleText(
                    'Contact Me',
                    style: TextStyle(
                      fontSize: 24.0,
                      fontWeight: FontWeight.bold,
                      color: kGreyColor.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  // Row(
                  //   children: [
                  //     const Icon(Icons.email),
                  //     const SizedBox(width: 8.0),
                  //     Text(
                  //       user.email??"",
                  //       style: TextStyle(
                  //         fontSize: 18.0,
                  //         color: kGreyColor.withValues(alpha: 0.7),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  const SizedBox(height: 8.0),
                  // Row(
                  //   children: [
                  //     const Icon(Icons.phone),
                  //     const SizedBox(width: 8.0),
                  //     Text(
                  //       user.contactMobilePhone??"",
                  //       style: TextStyle(
                  //         fontSize: 18.0,
                  //         color: kGreyColor.withValues(alpha: 0.7),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
