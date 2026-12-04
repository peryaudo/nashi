// SPDX-License-Identifier: Apache-2.0
// R5: as the public probe r5_value_range, with location 0 and length 9: archived with secure
// coding and read with ofClass: NSValue.self, rangeValue. May end the process.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_r5_value_range_other(_ r: Recorder) {
    let root = NSValue(range: NSRange(location: 0, length: 9))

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
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSValue.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))

    let range = (result as? NSValue)?.rangeValue
    r.record("range", range.map { [$0.location, $0.length] })
}
