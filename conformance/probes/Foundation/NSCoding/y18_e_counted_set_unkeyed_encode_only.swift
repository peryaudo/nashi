// SPDX-License-Identifier: Apache-2.0
// Y18(d): encode(with:) of NSCountedSet alone on an unkeyed recording coder; no initializer runs.
import Foundation
import ProbeKit

final class NSCy18_y18_e_counted_set_unkeyed_encode_only_Coder: NSCoder {
    var log: [String] = []
    override var allowsKeyedCoding: Bool { false }
    override var requiresSecureCoding: Bool { false }
    override func encode(_ object: Any?) { log.append("encode(_:) " + (object.map { ($0 is NSString) ? "NSString " + String(describing: $0) : "other" } ?? "nil")) }
    override func encode(_ data: Data) { log.append("encode(Data) \(data.count)") }
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {
        log.append("encodeValue " + String(cString: type))
    }
}

func probe_Foundation_NSCoding_y18_e_counted_set_unkeyed_encode_only(_ r: Recorder) {
    let coder = NSCy18_y18_e_counted_set_unkeyed_encode_only_Coder()
    let s = NSCountedSet(array: ["a", "a"])
    (s as NSCoding).encode(with: coder)
    r.record("log", coder.log)
}
