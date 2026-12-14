// SPDX-License-Identifier: Apache-2.0
// A default formatter beside an unkeyed coder that it is not read from.
import Foundation
import ProbeKit

private final class Dec: NSCoder {
    var log: [String] = []
    override var allowsKeyedCoding: Bool { false }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) {
        log.append("unkeyed value " + String(cString: type))
    }
}

func probe_Foundation_ByteCountFormatter_coder_unkeyed_before_decode(_ r: Recorder) {
    let coder = Dec()
    let f = ByteCountFormatter()
    r.record("keyed", coder.allowsKeyedCoding)
    r.record("string", f.string(fromByteCount: 1_572_864))
    r.record("log", coder.log)
}
