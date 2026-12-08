// SPDX-License-Identifier: Apache-2.0
// M2: a dictionary read from xml with mutableContainersAndLeaves, mutated where that option documents mutability: the counts and values afterwards.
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

/// The UTF-8 bytes of a string.
private func utf8(_ s: String) -> Data { Data(s.utf8) }

func probe_Foundation_PropertyList_m2_mutate_xml_leaves(_ r: Recorder) {
    let v = try? PropertyListSerialization.propertyList(from: utf8("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">\n<plist version=\"1.0\">\n<dict>\n\t<key>a</key>\n\t<array>\n\t\t<string>x</string>\n\t</array>\n\t<key>d</key>\n\t<dict>\n\t\t<key>k</key>\n\t\t<string>v</string>\n\t</dict>\n\t<key>s</key>\n\t<string>str</string>\n\t<key>x</key>\n\t<data>\n\tAQI=\n\t</data>\n</dict>\n</plist>\n"), options: .mutableContainersAndLeaves, format: nil)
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
