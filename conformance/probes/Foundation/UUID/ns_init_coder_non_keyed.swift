// SPDX-License-Identifier: Apache-2.0
// NSUUID(coder:) with a coder that does not allow keyed coding and yields no bytes.
import Foundation
import ProbeKit

private final class PlainCoder: NSCoder {
    override var allowsKeyedCoding: Bool { false }
    override func decodeBytes(forKey key: String, returnedLength lengthp: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? { nil }
}

func probe_Foundation_UUID_ns_init_coder_non_keyed(_ r: Recorder) {
    let c = PlainCoder()
    r.record("keyed", c.allowsKeyedCoding)
    let o = NSUUID(coder: c)
    r.record("result", o == nil ? "nil" : "object")
}
