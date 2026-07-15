import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:signature/signature.dart';

class SignatureScreen extends StatefulWidget {
  final SignatureController controller;
  final VoidCallback save;
  const SignatureScreen({super.key ,required this.save,required this.controller});

  @override
  _SignatureScreenState createState() => _SignatureScreenState();
}

class _SignatureScreenState extends State<SignatureScreen> {


  Uint8List ? exportedImage;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Digital Signature'),
      ),
      body: Column(
        children: <Widget>[
          Signature(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height/1.5,
            backgroundColor: kGreyColor.withValues(alpha: 0.2), controller: widget.controller,
          ),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              TextButton(
                onPressed: () {
                  widget.controller.clear();
                },
                child: Text('Clear'),
              ),
              ElevatedButton(
                onPressed:widget.save,
                child: Text('Save'),
              ),
            ],
          ),
        ],
      ),
    );
  }

}
