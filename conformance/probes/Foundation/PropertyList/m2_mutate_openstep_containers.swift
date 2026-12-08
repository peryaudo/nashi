// SPDX-License-Identifier: Apache-2.0
// M2: a dictionary read from openstep with mutableContainers, mutated where that option documents mutability: the counts and values afterwards.
import Foundation
import ProbeKit

/// The UTF-8 bytes of a string.
private func utf8(_ s: String) -> Data { Data(s.utf8) }

func probe_Foundation_PropertyList_m2_mutate_openstep_containers(_ r: Recorder) {
    let v = try? PropertyListSerialization.propertyList(from: utf8("{a = (x); d = {k = v;}; s = str; x = <0102>;}"), options: .mutableContainers, format: nil)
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
}
