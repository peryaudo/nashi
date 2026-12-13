// SPDX-License-Identifier: Apache-2.0
// Y18(d): one step short of the unkeyed NSSet encode that ended the process on the oracle.
import Foundation
import ProbeKit

final class NSCy18_y18_set_unkeyed_short_array_Coder: NSCoder {
    var log: [String] = []
    override var allowsKeyedCoding: Bool { false }
    override var requiresSecureCoding: Bool { false }
    override func encode(_ object: Any?) { log.append("encode(_:) " + (object.map { ($0 is NSString) ? "NSString " + String(describing: $0) : "other" } ?? "nil")) }
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {
        log.append("encodeValue " + String(cString: type))
    }
}

func probe_Foundation_NSCoding_y18_set_unkeyed_short_array(_ r: Recorder) {
    let coder = NSCy18_y18_set_unkeyed_short_array_Coder()
    r.record("allows_keyed", coder.allowsKeyedCoding)
    (NSArray(array: ["a"]) as NSCoding).encode(with: coder)
    r.record("encode_log", coder.log)
}
