// SPDX-License-Identifier: Apache-2.0
// U5: as the public probe u5_conditional_absent, with two sequential conditional objects not
// encoded elsewhere around an unconditional one.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

func probe_Foundation_NSCoding_u5_conditional_absent_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encodeConditionalObject(NSMutableString(string: "c1"))
    archiver.encode(NSString(string: "middle") as Any?)
    archiver.encodeConditionalObject(NSMutableString(string: "c2"))
    archiver.finishEncoding()
    guard let u = reader(archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    var out: [String?] = []
    for _ in 0..<3 { out.append((u.decodeObject() as? NSString).map { $0 as String }) }
    r.record("decoded", out)
}
