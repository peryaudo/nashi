// SPDX-License-Identifier: Apache-2.0
// U7: decodeTopLevelObject() (past_end). May end the process.
// Holdout twin: other inputs.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_u7_keyless_past_end_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode(NSString(string: "qr") as Any?)
    archiver.finishEncoding()
    let u = NSKeyedUnarchiver(forReadingWith: archiver.encodedData)
    u.decodingFailurePolicy = .setErrorAndReturn
    _ = try? u.decodeTopLevelObject()
    r.record("opened", true)
    var threw = false
    var caught: (any Error)? = nil
    var value: Any? = nil
    do {
        value = try u.decodeTopLevelObject()
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("thrown", errorInfo(caught))
    r.record("value", (value as? NSString).map { $0 as String })
    r.record("value_is_nil", value == nil)
    r.record("error_after", errorInfo(u.error))
}
