// SPDX-License-Identifier: Apache-2.0
// R5: count 1, location 40 then a zero length supplied while the coder gains a new error.
import Foundation
import ProbeKit

final class IXK_r5_unkeyed_decode_zero_length_with_new_error_other_Seq: NSCoder {
    var values: [UInt32]
    var pos = 0
    var log: [String] = []
    var failed: [String] = []
    var stored: NSError?
    let failAfter: Int
    init(values: [UInt32], failAfter: Int = -1) { self.values = values; self.failAfter = failAfter; super.init() }
    override var allowsKeyedCoding: Bool { false }
    override var error: (any Error)? { stored }
    override func failWithError(_ error: any Error) {
        let ns = error as NSError
        failed.append("\(ns.domain) \(ns.code)")
        stored = ns
    }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) {
        let t = String(cString: type)
        log.append("value " + t)
        let v: UInt32 = pos < values.count ? values[pos] : 0
        pos += 1
        if t == "I" || t == "i" { data.storeBytes(of: v, as: UInt32.self) }
        else if t == "q" || t == "Q" { data.storeBytes(of: UInt64(v), as: UInt64.self) }
        if failAfter >= 0 && pos == failAfter {
            stored = NSError(domain: "probe", code: 1)
        }
    }
    override func decodeObject() -> Any? { log.append("decodeObject"); return nil }
    override func decodeData() -> Data? { log.append("decodeData"); return nil }
}
private func IXK_r5_unkeyed_decode_zero_length_with_new_error_other_ranges(_ s: NSIndexSet) -> [[Int]] {
    var o: [[Int]] = []
    s.enumerateRanges { rg, _ in o.append([rg.location, rg.length]) }
    return o
}
func probe_Foundation_NSIndexSet_r5_unkeyed_decode_zero_length_with_new_error_other(_ r: Recorder) {
    let coder = IXK_r5_unkeyed_decode_zero_length_with_new_error_other_Seq(values: [1, 55, 0], failAfter: 3)
    let s = NSIndexSet(coder: coder)
    r.record("nil", s == nil)
    if let s = s {
        r.record("count", s.count)
        r.record("ranges", IXK_r5_unkeyed_decode_zero_length_with_new_error_other_ranges(s))
    }
    r.record("requests", coder.log)
    r.record("failed", coder.failed)
    r.record("error_set", coder.error != nil)
}
