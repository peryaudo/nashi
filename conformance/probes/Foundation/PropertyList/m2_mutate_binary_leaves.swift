// SPDX-License-Identifier: Apache-2.0
// M2: a dictionary read from binary with mutableContainersAndLeaves, mutated where that option documents mutability: the counts and values afterwards.
import Foundation
import ProbeKit

/// Lower-case hexadecimal digits of the bytes.
private func hex(_ d: Data) -> String {
    let digits = Array("0123456789abcdef")
    var s = ""
    for b in d {
        s.append(digits[Int(b >> 4)])
        s.append(digits[Int(b & 15)])
    }
    return s
}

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

func probe_Foundation_PropertyList_m2_mutate_binary_leaves(_ r: Recorder) {
    let v = try? PropertyListSerialization.propertyList(from: unhex("62706c6973743030d401020304050607085161516451735178a109d10a0b537374724201025178516b51760811131517191b1e222527290000000000000101000000000000000c0000000000000000000000000000002b"), options: .mutableContainersAndLeaves, format: nil)
    guard let root = v as? NSMutableDictionary else {
        r.record("root_mutable_cast", false)
        return
    }
    r.record("root_mutable_cast", true)
    root.setObject("n", forKey: "new" as NSString)
    r.record("root_count", root.count)
    if let a = root.object(forKey: "a") as? NSMutableArray {
        a.add("y")
        r.record("array_count", a.count)
    } else {
        r.record("array_count", nil)
    }
    if let d = root.object(forKey: "d") as? NSMutableDictionary {
        d.setObject("w", forKey: "j" as NSString)
        r.record("dictionary_count", d.count)
    } else {
        r.record("dictionary_count", nil)
    }
    if let s = root.object(forKey: "s") as? NSMutableString {
        s.append("!")
        r.record("string", s as String)
    } else {
        r.record("string", nil)
    }
    if let x = root.object(forKey: "x") as? NSMutableData {
        x.append(Data([3]))
        r.record("data", hex(x as Data))
    } else {
        r.record("data", nil)
    }
}
