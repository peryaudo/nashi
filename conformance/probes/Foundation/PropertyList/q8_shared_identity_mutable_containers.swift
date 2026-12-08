// SPDX-License-Identifier: Apache-2.0
// Q8: one inner array referenced twice by a binary array, read with mutable containers: whether the two elements are the same object.
import Foundation
import ProbeKit

/// The bytes the hexadecimal digits spell; any other character is skipped.
private func unhex(_ s: String) -> Data {
    var out: [UInt8] = []
    var high: UInt8? = nil
    for c in s.unicodeScalars {
        let v: UInt8
        switch c.value {
        case 48...57: v = UInt8(c.value - 48)
        case 97...102: v = UInt8(c.value - 87)
        default: continue
        }
        if let h = high {
            out.append(h << 4 | v)
            high = nil
        } else {
            high = v
        }
    }
    return Data(out)
}

func probe_Foundation_PropertyList_q8_shared_identity_mutable_containers(_ r: Recorder) {
    let v = try? PropertyListSerialization.propertyList(from: unhex("62706c6973743030a20101a1025161080b0d000000000000010100000000000000030000000000000000000000000000000f"), options: .mutableContainers, format: nil)
    let a = v as? NSArray
    r.record("count", a?.count)
    guard let a, a.count == 2 else { return }
    let x = a.object(at: 0) as AnyObject
    let y = a.object(at: 1) as AnyObject
    r.record("same_object", x === y)
}
