// SPDX-License-Identifier: Apache-2.0
// R1: an NSString holding the lone high surrogate 0xD800 between two letters, round-tripped: the
// code units, or the failure.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_r1_lone_surrogate(_ r: Recorder) {
    let units: [unichar] = [0x61, 0xD800, 0x62]
    let root = NSString(characters: units, length: units.count)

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
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSString.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))

    let decoded = result as? NSString
    r.record("utf16", decoded.map { s in (0..<s.length).map { Int(s.character(at: $0)) } })
}
