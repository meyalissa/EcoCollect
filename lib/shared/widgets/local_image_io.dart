import 'dart:io';

import 'package:flutter/widgets.dart';

Widget buildFileImage(String path, BoxFit fit, Widget error) =>
    Image.file(File(path), fit: fit, errorBuilder: (_, _, _) => error);
