// SPDX-License-Identifier: Apache-2.0
// B10: for ["k": ["a"]] in binary, the root index of the trailer and whether the root is the first object of the table.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_b10_root_object(_ r: Recorder) {
    let d = try? PropertyListSerialization.data(fromPropertyList: ["k": ["a"]], format: .binary, options: 0)
    r.record("ok", d != nil)
    guard let d, d.count >= 40 else { return }
    let bytes = [UInt8](d)
    func be(_ s: ArraySlice<UInt8>) -> Int { s.reduce(0) { $0 << 8 | Int($1) } }
    let n = bytes.count
    let offsetSize = Int(bytes[n - 26])
    let root = be(bytes[(n - 16)..<(n - 8)])
    let table = be(bytes[(n - 8)..<n])
    r.record("root_index", root)
    let at = table + root * offsetSize
    r.record("root_offset", at + offsetSize <= n ? be(bytes[at..<(at + offsetSize)]) : -1)
}
