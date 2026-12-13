// SPDX-License-Identifier: Apache-2.0
// Y13: NSStringFromClass of NSObject, a top-level and a nested Swift class.
// Holdout twin: other inputs.
import Foundation
import ProbeKit

final class NSC_y13_class_names_Plain: NSObject {}

enum NSC_y13_class_names_Holder {
    final class Leaf: NSObject {}
}

func probe_Foundation_NSCoding_y13_class_names_other(_ r: Recorder) {
    func split(_ name: String) -> [String: Any] {
        let dot = name.firstIndex(of: ".")
        let prefix = dot.map { String(name[name.startIndex..<$0]) } ?? name
        let after = dot.map { String(name[name.index(after: $0)...]) } ?? name
        return ["has_dot": dot != nil, "mangled": name.hasPrefix("_Tt"), "after_first_dot": after, "prefix": prefix]
    }
    func moduleMatches(_ name: String, _ type: Any.Type) -> Bool {
        let reflected = String(reflecting: type)
        let a = name.firstIndex(of: ".").map { String(name[name.startIndex..<$0]) } ?? name
        let b = reflected.firstIndex(of: ".").map { String(reflected[reflected.startIndex..<$0]) } ?? reflected
        return a == b
    }
    r.record("nsobject", NSStringFromClass(NSObject.self))
    let topName = NSStringFromClass(NSC_y13_class_names_Plain.self)
    var topInfo = split(topName)
    topInfo["prefix"] = nil
    r.record("top", topInfo)
    r.record("top_module_matches", moduleMatches(topName, NSC_y13_class_names_Plain.self))
    let nestedName = NSStringFromClass(NSC_y13_class_names_Holder.Leaf.self)
    var nestedInfo = split(nestedName)
    nestedInfo["prefix"] = nil
    let reflected = String(reflecting: NSC_y13_class_names_Holder.Leaf.self)
    let module = reflected.firstIndex(of: ".").map { String(reflected[reflected.startIndex..<$0]) } ?? reflected
    let moduleToken = "\(module.count)\(module)"
    if nestedName.hasPrefix("_Tt"), let range = nestedName.range(of: moduleToken) {
        nestedInfo["after_first_dot"] = String(nestedName[nestedName.startIndex..<range.lowerBound]) + "<module>" + String(nestedName[range.upperBound...])
        nestedInfo["module_token_found"] = true
    } else {
        nestedInfo["module_token_found"] = false
    }
    r.record("nested", nestedInfo)
    r.record("nested_module_matches", moduleMatches(nestedName, NSC_y13_class_names_Holder.Leaf.self))
}
