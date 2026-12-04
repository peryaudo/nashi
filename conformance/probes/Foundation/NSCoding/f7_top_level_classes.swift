// SPDX-License-Identifier: Apache-2.0
// F7: decodeTopLevelObject(of: [NSString.self], forKey:) of a key holding an NSData: whether it
// threw (domain and code), whether the value is an NSData and its bytes, and error of the
// unarchiver afterwards.
import Foundation
import ProbeKit

/// The archive an archiver from init(requiringSecureCoding: true) makes of what `body` encodes.
private func keyedArchive(_ body: (NSKeyedArchiver) -> Void) -> Data {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    body(archiver)
    archiver.finishEncoding()
    return archiver.encodedData
}

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_f7_top_level_classes(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(NSData(data: Data([1])), forKey: "d")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    var threw = false
    var caught: (any Error)? = nil
    var value: Any? = nil
    do {
        value = try u.decodeTopLevelObject(of: [NSString.self], forKey: "d")
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("thrown", errorInfo(caught))
    r.record("value_is_nil", value == nil)
    r.record("is_data", value is NSData)
    r.record("bytes", (value as? NSData).map { Array($0 as Data).map { Int($0) } })
    r.record("error_after", errorInfo(u.error))
}
