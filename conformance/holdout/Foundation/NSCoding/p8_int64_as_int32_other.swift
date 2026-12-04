// SPDX-License-Identifier: Apache-2.0
// P8: as the public probe p8_int64_as_int32, below the range: Int64(Int32.min) - 1 read with
// decodeInt32(forKey:): the value, error, and a later decodeInteger of a key holding 9. May
// end the process.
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

func probe_Foundation_NSCoding_p8_int64_as_int32_other(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(Int64(Int32.min) - 1, forKey: "big")
        a.encode(Int(9), forKey: "four")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let value = u.decodeInt32(forKey: "big")
    r.record("value", value)
    r.record("error", errorInfo(u.error))
    r.record("later", u.decodeInteger(forKey: "four"))
}
