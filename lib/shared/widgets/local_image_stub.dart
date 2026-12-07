import 'package:flutter/widgets.dart';

Widget buildFileImage(String path, BoxFit fit, Widget error) =>
    Image.network(path, fit: fit, errorBuilder: (_, _, _) => error);
