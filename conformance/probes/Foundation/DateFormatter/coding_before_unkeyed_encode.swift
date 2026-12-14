// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class UnkeyedEncoder: NSCoder {
    var types: [String] = []
    override var allowsKeyedCoding: Bool { false }

    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at address: UnsafeRawPointer) {
        types.append(String(cString: type))
    }
}

func probe_Foundation_DateFormatter_coding_before_unkeyed_encode(_ r: Recorder) {
    let formatter = DateFormatter()
    let coder = UnkeyedEncoder()
    r.record("keyed", coder.allowsKeyedCoding)
    r.record("dateStyle", Int(formatter.dateStyle.rawValue))
    r.record("timeStyle", Int(formatter.timeStyle.rawValue))
    r.record("encodedTypes", coder.types)
}
