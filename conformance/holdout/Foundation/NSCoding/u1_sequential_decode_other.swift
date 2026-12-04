// SPDX-License-Identifier: Apache-2.0
// U1: as the public probe u1_sequential_decode, with the string "y", the bytes [3] and the
// Int 4: decodeObject(), decodeData() and decodeInteger(forKey: "k") on an unarchiver from
// init(forReadingFrom:). May end the process.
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

func probe_Foundation_NSCoding_u1_sequential_decode_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode(NSString(string: "y") as Any?)
    archiver.encode(Data([3]))
    archiver.encode(Int(4), forKey: "k")
    archiver.finishEncoding()
    let data = archiver.encodedData
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let object = u.decodeObject()
    r.record("object", (object as? NSString).map { $0 as String })
    let data2 = u.decodeData()
    r.record("data", data2.map { Array($0).map { Int($0) } })
    r.record("k", u.decodeInteger(forKey: "k"))
    r.record("error", errorInfo(u.error))
}
