// SPDX-License-Identifier: Apache-2.0
// R12: [[1], [2, 3]] bridged, read with unarchivedArrayOfObjects(ofClasses: [NSArray.self,
// NSNumber.self]): the nested values.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_r12_nested_classes(_ r: Recorder) {
    let root: Any = [[1], [2, 3]]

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
        result = try NSKeyedUnarchiver.unarchivedArrayOfObjects(ofClasses: [NSArray.self, NSNumber.self] as [AnyClass], from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))

    r.record("values", (result as? [Any])?.map { ($0 as? [Any])?.map { ($0 as? NSNumber)?.intValue } })
}
