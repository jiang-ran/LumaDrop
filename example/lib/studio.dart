import 'dart:convert';
import 'dart:js_interop';
import 'package:flutter/material.dart';
import 'package:luma_drop/luma_drop.dart';
import 'main.dart' show Backdrop, labels, icons;

@JS('connectStudio')
external void connectStudio(JSFunction listener);

void main() => runApp(const Studio());

class Studio extends StatefulWidget {
  const Studio({super.key});
  @override
  State<Studio> createState() => _StudioState();
}

class _StudioState extends State<Studio> {
  Map<String, dynamic> values = {};
  int index = 0;
  int epoch = 0;
  bool saved = false;
  @override
  void initState() {
    super.initState();
    connectStudio(((JSString data) {
      if (!mounted) return;
      setState(() {
        values = jsonDecode(data.toDart) as Map<String, dynamic>;
        if (values['replay'] == true) epoch++;
      });
    }).toJS);
  }

  double n(String k) => (values[k] as num).toDouble();
  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const SizedBox.shrink();
    final dark = values['night'] == true;
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
        home: LumaColors(
            dayPalette:
                LumaPalette.values.firstWhere((p) => p.name == values["dayPalette"], orElse: () => LumaPalette.blossom),
            palette:
                LumaPalette.values.firstWhere((p) => p.name == values['palette'], orElse: () => LumaPalette.twilight),
            child: Scaffold(
                body: Backdrop(
                    night: dark,
                    child: Center(
                        child: SingleChildScrollView(
                            child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(key: ValueKey(epoch), mainAxisSize: MainAxisSize.min, children: [
                                  SizedBox(
                                      width: n('width'),
                                      child: LumaDropBar(
                                          index: index,
                                          labels: labels,
                                          icons: icons,
                                          onChanged: (i) => setState(() => index = i),
                                          height: n('height'),
                                          lensWidth: n('lens'),
                                          iconSize: n('icon'),
                                          fontSize: n('font'),
                                          blur: n('blur'),
                                          duration: Duration(milliseconds: n('duration').round()),
                                          showThreads: values['threads'] == true)),
                                  const SizedBox(height: 36),
                                  LumaDropButton(
                                      label: saved ? 'Saved' : 'Save',
                                      icon: saved ? Icons.check_rounded : Icons.favorite_outline_rounded,
                                      onPressed: () => setState(() => saved = !saved),
                                      height: n('button'),
                                      horizontalPadding: n('padding'),
                                      iconSize: n('bi'),
                                      fontSize: n('bf'),
                                      blur: n('blur'))
                                ]))))))));
  }
}
