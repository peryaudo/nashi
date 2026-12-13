// SPDX-License-Identifier: Apache-2.0
// R10: (-6, 9) added to a mutable set holding index 70: count and ranges.
import Foundation
import ProbeKit

private func IXK_r10_negative_add_to_high_other_hex(_ d: Data) -> String {
    let digits = Array("0123456789abcdef")
    var s = ""
    for b in d { s.append(digits[Int(b >> 4)]); s.append(digits[Int(b & 15)]) }
    return s
}
private func IXK_r10_negative_add_to_high_other_hexBytes(_ p: UnsafeRawPointer?, _ n: Int) -> String {
    guard let p = p, n > 0 else { return "" }
    return IXK_r10_negative_add_to_high_other_hex(Data(bytes: p, count: n))
}
private func IXK_r10_negative_add_to_high_other_pack(_ ranges: [(Int, Int)]) -> Data {
    var out = Data()
    func put(_ v: Int) {
        var u = UInt(bitPattern: v)
        while u >= 0x80 { out.append(UInt8(u & 0x7f) | 0x80); u >>= 7 }
        out.append(UInt8(u))
    }
    for (l, n) in ranges { put(l); put(n) }
    return out
}
private func IXK_r10_negative_add_to_high_other_ranges(_ s: NSIndexSet) -> [[Int]] {
    var o: [[Int]] = []
    s.enumerateRanges { rg, _ in o.append([rg.location, rg.length]) }
    return o
}
private func IXK_r10_negative_add_to_high_other_build(_ ranges: [(Int, Int)]) -> NSMutableIndexSet {
    let m = NSMutableIndexSet()
    for (l, n) in ranges { m.add(in: NSRange(location: l, length: n)) }
    return m
}
func probe_Foundation_NSIndexSet_r10_negative_add_to_high_other(_ r: Recorder) {
    let set = IXK_r10_negative_add_to_high_other_build([(90, 1)])
    set.add(in: NSRange(location: -3, length: 5))
    r.record("count", set.count)
    r.record("ranges", IXK_r10_negative_add_to_high_other_ranges(set))
}
