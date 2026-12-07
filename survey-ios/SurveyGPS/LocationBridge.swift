import CoreLocation
import UIKit

/// Runs the GPS natively and hands every position to the web app.
///
/// Updates keep coming while the screen is locked or another app is open (background location mode).
/// The web page can't run then, so positions are held here and delivered in one batch when the app is back.
final class LocationBridge: NSObject, CLLocationManagerDelegate {
    var deliver: (([[String: Any]]) -> Void)?
    var deliverError: ((Int, String) -> Void)?
    var deliverHeading: ((Double, Double, Bool) -> Void)?

    private let manager = CLLocationManager()
    private var wanted = false
    private var active = true
    private var held: [[String: Any]] = []
    private let maxHeld = 20000

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = kCLDistanceFilterNone
        manager.activityType = .other
        manager.pausesLocationUpdatesAutomatically = false
        manager.headingFilter = 1
        let nc = NotificationCenter.default
        nc.addObserver(self, selector: #selector(appBecameActive), name: UIApplication.didBecomeActiveNotification, object: nil)
        nc.addObserver(self, selector: #selector(appResignedActive), name: UIApplication.willResignActiveNotification, object: nil)
    }

    func start() {
        wanted = true
        switch manager.authorizationStatus {
        case .notDetermined: manager.requestWhenInUseAuthorization()
        case .denied, .restricted: deliverError?(1, "Location is off for Survey GPS")
        default: begin()
        }
    }

    func stop() {
        wanted = false
        manager.stopUpdatingLocation()
        manager.allowsBackgroundLocationUpdates = false
        held.removeAll()
    }

    func startHeading() {
        guard CLLocationManager.headingAvailable() else { return }
        manager.startUpdatingHeading()
    }

    func stopHeading() {
        manager.stopUpdatingHeading()
    }

    private func begin() {
        guard wanted else { return }
        if manager.accuracyAuthorization == .reducedAccuracy {
            manager.requestTemporaryFullAccuracyAuthorization(withPurposeKey: "Survey")
        }
        manager.allowsBackgroundLocationUpdates = true
        manager.showsBackgroundLocationIndicator = true
        manager.startUpdatingLocation()
    }

    @objc private func appBecameActive() {
        active = true
        guard !held.isEmpty else { return }
        let batch = held
        held.removeAll()
        deliver?(batch)
    }

    @objc private func appResignedActive() {
        active = false
    }

    // MARK: CLLocationManagerDelegate

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard wanted else { return }
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways: begin()
        case .denied, .restricted: deliverError?(1, "Location is off for Survey GPS")
        default: break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let fixes = locations.filter { $0.horizontalAccuracy >= 0 }.map(Self.json)
        guard !fixes.isEmpty else { return }
        if active {
            deliver?(fixes)
        } else {
            held.append(contentsOf: fixes)
            if held.count > maxHeld { held.removeFirst(held.count - maxHeld) }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        guard let e = error as? CLError else { return }
        switch e.code {
        case .denied: deliverError?(1, "Location is off for Survey GPS")
        case .locationUnknown, .headingFailure: break // temporary: Core Location keeps trying
        default: deliverError?(2, e.localizedDescription)
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        guard newHeading.headingAccuracy >= 0 else { return }
        let isTrue = newHeading.trueHeading >= 0 // true north needs a location fix; otherwise magnetic
        deliverHeading?(isTrue ? newHeading.trueHeading : newHeading.magneticHeading, newHeading.headingAccuracy, isTrue)
    }

    func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool {
        true
    }

    private static func json(_ l: CLLocation) -> [String: Any] {
        var f: [String: Any] = [
            "lat": l.coordinate.latitude,
            "lon": l.coordinate.longitude,
            "acc": l.horizontalAccuracy,
            "t": (l.timestamp.timeIntervalSince1970 * 1000).rounded(),
        ]
        if l.verticalAccuracy > 0 {
            f["alt"] = l.altitude // above mean sea level, as Safari reports it
            f["vacc"] = l.verticalAccuracy
        }
        if l.course >= 0 { f["hdg"] = l.course }
        if l.speed >= 0 { f["spd"] = l.speed }
        return f
    }
}
