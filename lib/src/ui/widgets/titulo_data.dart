// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rep_p_mobile/src/ui/cores.dart';
import 'package:rep_p_mobile/src/ui/fonts.dart';

class BagdeDyaOfWeek extends StatelessWidget {
   BagdeDyaOfWeek({
    required this.day,
    super.key,
  });
  
   String day;

  String formatarData(String dataOriginal) {
    print('BagdeDyaOfWeek recebeu: $dataOriginal');
    try{
      final clean = dataOriginal.split('T').first;

      DateTime dateTime;

      if(clean.contains('/')){
        final partes = clean.split('/');
        dateTime = DateTime(
          int.parse(partes[2]), // ano
          int.parse(partes[0]), // mes
          int.parse(partes[1]), // dia
        );
      }else {
        dateTime = DateTime.parse(clean);
      }
      DateFormat formatter = DateFormat("dd 'de' MMMM 'de' yyyy", 'pt_BR');
      return formatter.format(dateTime);
    }catch (e){
      return dataOriginal;
    }
     // DateTime dateTime = DateTime.parse(dataOriginal);
    // DateFormat formatter = DateFormat("dd 'de' MMMM 'de' yyyy", 'pt_BR');
    // return formatter.format(dateTime);
  }


  @override
  Widget build(BuildContext context) {
  day = formatarData(day);
    return Container(
      margin: EdgeInsets.all(2),
      height: 20,
      // decoration: BoxDecoration(
      //   borderRadius: BorderRadius.circular(7),
      //   color: Colors.green,//PaletaCores.backgroundBlue,
      // ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0.1),
          child: Text(
            day,
            style: Fonts.textStyleTituloEdit
                .copyWith(color: Colors.black, fontSize: 14),
          ),
        ),
      ),
    );
  }
}