import 'package:flutter/material.dart';

const atlasMapColorFilter = ColorFilter.matrix([
  .33,
  .43,
  .04,
  0,
  46,
  .13,
  .63,
  .04,
  0,
  46,
  .13,
  .43,
  .24,
  0,
  46,
  0,
  0,
  0,
  1,
  0,
]);

const atlasDarkMapColorFilter = ColorFilter.matrix([
  -.3,
  -.4,
  -.1,
  0,
  220,
  -.2,
  -.45,
  -.15,
  0,
  225,
  -.15,
  -.35,
  -.25,
  0,
  230,
  0,
  0,
  0,
  1,
  0,
]);
ColorFilter atlasTileFilter(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? atlasDarkMapColorFilter
    : atlasMapColorFilter;
Color atlasMapBackground(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xff182638)
    : const Color(0xffe7e7dc);
