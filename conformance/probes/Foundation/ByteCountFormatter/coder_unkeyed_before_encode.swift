// SPDX-License-Identifier: Apache-2.0
// A changed formatter beside an unkeyed coder that it is not sent to.
import Foundation
import ProbeKit

private final class Enc: NSCoder {
    var log: [String] = []
    override var allowsKeyedCoding: Bool { false }
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {
        log.append("unkeyed value " + String(cString: type))
    }
}

func probe_Foundation_ByteCountFormatter_coder_unkeyed_before_encode(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = .useMB
    f.isAdaptive = false
    let coder = Enc()
    r.record("keyed", coder.allowsKeyedCoding)
    r.record("string", f.string(fromByteCount: 1_572_864))
    r.record("log", coder.log)
}
