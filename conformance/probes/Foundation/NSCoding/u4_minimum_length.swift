// SPDX-License-Identifier: Apache-2.0
// U4: decodeBytes(withMinimumLength: 4) of the three sequential bytes [7, 8, 9]: nil and error, or
// the bytes. May end the process.
import Foundation
import ProbeKit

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

func probe_Foundation_NSCoding_u4_minimum_length(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let bytes: [UInt8] = [7, 8, 9]
    archiver.encodeBytes(bytes, length: bytes.count)
    archiver.finishEncoding()
    let data = archiver.encodedData
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let p = u.decodeBytes(withMinimumLength: 4)
    r.record("is_nil", p == nil)
    r.record("error", errorInfo(u.error))
}
