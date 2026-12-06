# Field Survey GPS (iPhone web app)

A phone app for collecting topographic field data with the iPhone's GPS: live coordinates and
elevation, recording coded points (single shots or averaged), connecting them into linework,
sketching on the plot, and exporting for CAD/GIS. It runs in Safari and installs to the Home Screen.
It needs no App Store install and works without signal once installed.

Open it at **https://offearon-ai.github.io/ema-scanner/survey/** (after it is published to GitHub Pages),
then in Safari tap **Share › Add to Home Screen**.

## What it does

- **Live position**: Northing / Easting (UTM, WGS84) and elevation, with horizontal and vertical
  accuracy. Tap the numbers to switch to latitude / longitude / altitude.
- **Record points**: code chips (GND, EP, CL, BLDG, FNC, WALL, TOP, TOE, DRN, TREE, POLE, MH, CTRL,
  plus your own), auto-numbered names, description, single shot or averaging for 5 s – 2 min with
  an accuracy filter. Elevation = GPS altitude − phone height.
- **Linework**: *Join* connects consecutive shots of the same code (each code keeps its own line,
  so you can pick up a fence and a road edge on the same walk); *End line* / *Close shape*.
  *Connect* joins existing points afterwards.
- **Auto**: records a point every 1–50 m while you walk (ground profiles, road edges).
- **Plot**: pan and pinch-zoom; points coloured by code with names and elevations; your position
  with its accuracy circle; GPS track; grid, scale bar and north arrow; optional satellite or street
  background; contour preview from a TIN of the point elevations.
- **Sketch**: draw with a finger and place notes. Drawings are stored in ground coordinates.
- **Measure**: distance, azimuth, quadrant bearing, ΔZ, slope between points or places.
  Closed shapes show area and perimeter, with a bearings-and-distances table.
- **Go to**: walk back to any point using distance, bearing, ΔN/ΔE/ΔZ and an arrow (compass optional).
  Import design or control points (PNEZD CSV) and use *Go to* to find them.
- **Calibrate**: record a benchmark or control point, enter its known N/E/Z, and every point is shifted
  to your site datum (or to a local grid such as 1000/1000/100).
- **Export**: PNEZD CSV (Civil 3D, Carlson), full CSV (with lat/lon, UTM, accuracy, time), DXF R12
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

## Field tips

- Allow location: iPhone Settings › Privacy & Security › Location Services › Safari Websites →
  *While Using the App*, *Precise Location* on.
- GPS stops when the screen locks. The app keeps the screen on while GPS runs (if it still dims, set
  Auto-Lock to Never while surveying).
- Data lives in the phone's web storage (about 5 MB, shared with the EMA app on this site). Export a
  backup after each field day.
