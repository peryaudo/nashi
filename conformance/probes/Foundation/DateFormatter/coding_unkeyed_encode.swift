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

func probe_Foundation_DateFormatter_coding_unkeyed_encode(_ r: Recorder) {
    let coder = UnkeyedEncoder()
    DateFormatter().encode(with: coder)
    r.record("outcome", "returned")
    r.record("encodedTypes", coder.types)
}
