# Field Survey GPS: iPhone app (Xcode project)

This builds **Survey GPS** as a real iPhone app. It runs the same survey app as the web version, which it
bundles from `../survey` when you build. The native app adds:

- **GPS keeps running with the screen locked** or another app open (iPhone shows a blue location badge).
  Positions taken meanwhile, including *Auto* points, are added when you come back to the app.
- **True-north compass** from the iPhone, so stakeout arrows and compass offsets don't need a declination.
- **Exports open the iPhone share sheet** (Save to Files, AirDrop, Mail, WhatsApp…).
- **Safety copy of your data** in the app's own folder (Files › On My iPhone › Survey GPS ›
  `SurveyGPS-data.json`). If iOS ever clears web storage, the app puts it back by itself.
- Opens instantly with no signal; nothing to install from Safari.

## What you need

- A Mac with **Xcode 15 or newer**, free from the Mac App Store.
- An iPhone with iOS 15 or newer and its cable.
- An Apple ID (a free one works).

## Build and install

1. **Get the code.** On GitHub open `offearon-ai/ema-scanner`, switch to the branch
   `claude/kind-bohr-c4cu47`, then **Code › Download ZIP** and unzip it. Or use
   `git clone -b claude/kind-bohr-c4cu47 https://github.com/offearon-ai/ema-scanner.git`.
2. Double-click **`survey-ios/SurveyGPS.xcodeproj`** to open it in Xcode.
3. **Xcode › Settings › Accounts › +** and sign in with your Apple ID.
4. In the left sidebar click the blue **SurveyGPS** project, select the **SurveyGPS** target, open
   **Signing & Capabilities** and choose your name under **Team** (it says *Personal Team* for a free Apple ID).
   If Xcode says the bundle identifier isn't available, change **Bundle Identifier** to something of your own,
   e.g. `com.yourname.surveygps`.
5. Connect the iPhone with the cable, unlock it and tap **Trust**. On the iPhone turn on
   **Settings › Privacy & Security › Developer Mode** (it restarts). The switch appears after the iPhone
   has been connected to Xcode once.
6. At the top of Xcode pick **your iPhone** as the run destination and press **▶ Run** (⌘R).
7. The first time, the iPhone won't open the app until you trust yourself as the developer:
   **Settings › General › VPN & Device Management ›** your Apple ID **› Trust**.
8. Open **Survey GPS**, tap **Start GPS** and allow location **While Using the App** with
   **Precise Location** on.

### How long it lasts

- **Free Apple ID:** the app stops opening after **7 days**. Connect the iPhone and press ▶ again in Xcode;
  your points stay.
- **Apple Developer Program ($99 a year):** installs last a year, you can share the app with your crew
  through **TestFlight**, and you can publish it on the App Store.

## Moving your data from the Home Screen version

The app keeps its own data, separate from Safari. In the Home Screen version tap **Project › Project
backup** and save the file to Files. Then in the new app tap **Project › Restore backup** and pick it.
Do this for each project.

## Updating

The app includes the copy of `survey/` that was in the folder when you built it. To get a newer version,
download or `git pull` the latest code and press ▶ again.

## Notes

- GPS keeps running in the background until you tap **Stop**. Stop it when you're done to save battery.
- Accuracy is the iPhone's (a few metres). An external GNSS/RTK receiver that feeds iPhone Location
  Services (EOS Arrow, Bad Elf…) works here as in Safari, and also keeps running with the screen locked.
- The project has no third-party code: three Swift files (`SurveyGPS/`), an Info.plist and the app icon.
  The web page talks to the app through a small bridge in `WebViewController.swift`.

## If Xcode shows an error

- *Signing for "SurveyGPS" requires a development team*: do step 4.
- *Failed to register bundle identifier*: change the Bundle Identifier (step 4).
- *Developer Mode disabled* or *Untrusted Developer* on the iPhone: steps 5 and 7.
- Anything else: copy the red error text and send it to me.
