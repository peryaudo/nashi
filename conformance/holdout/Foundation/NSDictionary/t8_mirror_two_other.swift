// SPDX-License-Identifier: Apache-2.0
// T8: customMirror of a dictionary: the number of children, the display style, whether every label is nil.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// The case name of a mirror's display style, or "nil".
private func styleName(_ style: Mirror.DisplayStyle?) -> String {
    guard let style = style else { return "nil" }
    switch style {
        case .struct: return "struct"
        case .class: return "class"
        case .enum: return "enum"
        case .tuple: return "tuple"
        case .optional: return "optional"
        case .collection: return "collection"
        case .dictionary: return "dictionary"
        case .set: return "set"
        @unknown default: return "unknown"
    }
}

func probe_Foundation_NSDictionary_t8_mirror_two_other(_ r: Recorder) {
    let d = native([("x", num(1)), ("y", num(2)), ("z", num(3))])
    let mirror = d.customMirror
    r.record("children", mirror.children.count)
    r.record("style", styleName(mirror.displayStyle))
    r.record("labels_nil", mirror.children.allSatisfy { $0.label == nil })
}
