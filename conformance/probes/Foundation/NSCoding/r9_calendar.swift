// SPDX-License-Identifier: Apache-2.0
// R9: a Gregorian NSCalendar with firstWeekday 2 round-tripped: calendarIdentifier and
// firstWeekday.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_r9_calendar(_ r: Recorder) {
    let root = NSCalendar(calendarIdentifier: .gregorian)!
    root.firstWeekday = 2

    var archived = false
    var data = Data()
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)
        archived = true
    } catch {
        r.record("archive_error", errorInfo(error))
    }
    r.record("archived", archived)
    var threw = false
    var caught: (any Error)? = nil
    var result: Any? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSCalendar.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))

    let calendar = result as? NSCalendar
    r.record("identifier", calendar?.calendarIdentifier.rawValue)
    r.record("first_weekday", calendar?.firstWeekday)
}
