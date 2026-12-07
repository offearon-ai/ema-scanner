# Field Survey GPS (iPhone web app)

A phone data collector for topographic field work with the iPhone's GPS: live coordinates and
elevation, coded points (single shots or averaged) with attributes, offset shots, linework with
field-to-finish codes, stakeout, a field book, sketching on the plot, and exports for CAD/GIS. It runs in Safari and installs to the Home Screen.
It needs no App Store install and works without signal once installed.

Open it at **https://offearon-ai.github.io/ema-scanner/survey/**, then in Safari tap **Share › Add to Home Screen**.

There is also a native iPhone app built from the same code, which keeps GPS running with the screen locked.
See [`../survey-ios/README.md`](../survey-ios/README.md) to build it with Xcode on a Mac.

## What it does

- **Live position**: Northing / Easting (UTM, WGS84) and elevation, with horizontal and vertical
  accuracy. Tap the numbers to switch to latitude / longitude / altitude.
- **Record points**: code chips (GND, EP, CL, BLDG, FNC, WALL, TOP, TOE, DRN, TREE, POLE, MH, CTRL, STK,
  plus your own), auto-numbered names, description, single shot or averaging for 5 s – 2 min with
  an accuracy filter. Elevation = GPS altitude − phone height.
- **Linework**: *Join* connects consecutive shots of the same code (each code keeps its own line,
  so you can pick up a fence and a road edge on the same walk); *End line* / *Close shape*.
  *Connect* joins existing points afterwards.
- **Auto**: records a point every 1–50 m while you walk (ground profiles, road edges).
- **Attributes per code**: e.g. tree species, trunk diameter, height and crown spread; pole type and
  number; manhole type and depth to invert; road surface. The form opens after each shot, starts from the
  last values used for that code, and the values go into the full CSV, GeoJSON and KML. Edit the
  attribute lists (text, number or pick-list) under *Project › Point codes*.
- **Offset shots**: for features you can't occupy (tree centre, building corner, middle of a road).
  Enter a horizontal distance and direction, or right/left and forward/back from the way you face, plus ΔZ.
  Measure from your GPS position (applied to the next Record) or from any recorded point. Directions accept
  decimal degrees, DMS (`123 30 15`, `123-30-15`) or quadrant bearings (`N 45 30 E`). You can also take
  the direction from the compass or aim at a point. The station and offset are stored with the point.
- **Plot**: pan and pinch-zoom; points coloured by code with names and elevations; your position
  with its accuracy circle; GPS track; grid, scale bar and north arrow; satellite or street
  background (one tap on *Map*; it needs mobile data or Wi-Fi); contour preview from a TIN of the point elevations.
- **Pick points from the map**: choose *Pick*, then tap the satellite map or plot where a point goes; tap again
  to move the pin, and zoom in for precision. *Save point* stores it with the current code and next point
  name; *Go there* stakes out to it without saving. Inside your surveyed area the elevation is read from the
  surface of your shots; elsewhere you can type one. Picked points draw as hollow diamonds and are marked
  `map` in the point list, exports and field book, so they are never mistaken for measured points. They are
  left out of the contours, and imagery is often 1–5 m off, so check on site before relying on them.
- **Sketch**: draw with a finger and place notes. Drawings are stored in ground coordinates.
- **Measure**: distance, azimuth, quadrant bearing, ΔZ, slope between points or places.
  Closed shapes show area and perimeter, with a bearings-and-distances table.
- **Stakeout**: tap a point and *Stake*. You get distance, walking directions ("North 1.20 · West 0.35",
  or Forward/Right with the compass on), an arrow, and cut/fill against the design elevation. The card turns
  green and beeps inside your tolerance. ◀ ▶ step through imported design points. *Store staked* records
  an STK point with the design-vs-staked differences, and the *Stakeout report* CSV lists them all.
  **Line stakeout** gives station (0+023.456) and offset right/left of any line. *Go to station* stakes a
  station and offset, with ± station steps.
- **Field book**: every shot (raw lat/lon/altitude, phone height, accuracy, number of fixes), offset, stake,
  edit (old → new), deletion, calibration and line change is logged. View it under *Points › Field book*;
  export it as text.
- **Calibrate**: record a benchmark or control point, enter its known N/E/Z, and every point is shifted
  to your site datum (or to a local grid such as 1000/1000/100).
- **Field-to-finish**: a PNEZD CSV where each description carries linework codes: Civil 3D
  (`EP B` … `EP` … `EP E`, `CLS` to close), Carlson (`ST` / `END` / `CLO`) or your own. Lines that share a code
  are numbered as separate figures (`EP1`, `EP2`). A point on two lines gets both codes (`BLDG1 E FNC1 B`). It warns
  if a line connects points out of recording order, since field-to-finish connects in point order.
- **Export**: PNEZD CSV (Civil 3D, Carlson), full CSV (with lat/lon, UTM, accuracy, attributes, time), DXF R12
  (points on layers per code, names, elevations, 3D polylines, sketch, contours if shown), KML,
  GeoJSON, PNG of the plot, and a JSON backup you can restore. On iPhone, files go to the share sheet
  (Save to Files, Mail, AirDrop, WhatsApp…).
- Several projects; everything is saved on the phone as you work.

## Accuracy, honestly

The iPhone's own GPS is usually within 3–5 m horizontally under open sky. Its elevation is often 5–10 m
off and drifts with the weather. Averaging and calibration on a benchmark help, but this is
reconnaissance / sketch-grade data, not engineering topography. For centimetre work, connect an
external GNSS/RTK receiver that feeds iPhone Location Services (e.g. EOS Arrow, Bad Elf). The app
then receives its positions automatically.

Stakeout and offsets inherit that accuracy. With phone GPS a stake is only within a few metres of the
design point, and cut/fill is only as good as the GPS elevation, so use them to find marks and check
features, not to set out construction. The phone compass is good to a few degrees. Enter your magnetic
declination in Settings, and for offsets longer than a few metres prefer *aim at a point* or right/forward
along a known line.

## Field tips

- Allow location: iPhone Settings › Privacy & Security › Location Services › Safari Websites →
  *While Using the App*, *Precise Location* on.
- GPS stops when the screen locks. The app keeps the screen on while GPS runs (if it still dims, set
  Auto-Lock to Never while surveying).
- Data lives in the phone's web storage (about 5 MB, shared with the EMA app on this site). Export a
  backup after each field day.
