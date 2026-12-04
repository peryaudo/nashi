// SPDX-License-Identifier: Apache-2.0
// R11: [1, 2, 3] bridged, read with unarchivedObject(ofClass: NSArray.self): fails because
// NSNumber is not named, or succeeds (the count, and the elements as integers where each is an
// NSNumber).
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_r11_array_without_number(_ r: Recorder) {
    let root: Any = [1, 2, 3]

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
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSArray.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))

    r.record("result_is_nil", result == nil)
    r.record("count", (result as? NSArray)?.count)
    let numbers = (result as? NSArray).flatMap { array -> [Int]? in
        let elements = array.compactMap { $0 as? NSNumber }
        return elements.count == array.count ? elements.map { $0.intValue } : nil
    }
    r.record("numbers", numbers)
}
