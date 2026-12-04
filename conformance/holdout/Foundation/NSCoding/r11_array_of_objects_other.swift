// SPDX-License-Identifier: Apache-2.0
// R11: as the public probe r11_array_of_objects, with [-4, 0] and the class form
// unarchivedArrayOfObjects(ofClasses: [NSNumber.self]).
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_r11_array_of_objects_other(_ r: Recorder) {
    let root: Any = [-4, 0]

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
        result = try NSKeyedUnarchiver.unarchivedArrayOfObjects(ofClasses: [NSNumber.self] as [AnyClass], from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))

    r.record("values", (result as? [Any])?.map { ($0 as? NSNumber)?.intValue })
}
