// SPDX-License-Identifier: Apache-2.0
// U4: as the public probe u4_minimum_length, decodeBytes(withMinimumLength: 3) of the two
// sequential bytes [1, 2]: nil and error, or the bytes. May end the process.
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

func probe_Foundation_NSCoding_u4_minimum_length_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let bytes: [UInt8] = [1, 2]
    archiver.encodeBytes(bytes, length: bytes.count)
    archiver.finishEncoding()
    let data = archiver.encodedData
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let p = u.decodeBytes(withMinimumLength: 3)
    r.record("is_nil", p == nil)
    r.record("error", errorInfo(u.error))
}
