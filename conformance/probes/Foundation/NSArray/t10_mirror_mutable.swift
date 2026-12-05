// SPDX-License-Identifier: Apache-2.0
// T10: customMirror of mutable: children, display style, labels, values, subject type (whether it is NSArray, the receiver's dynamic type, or NSMutableArray).
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// A display style as a string the probe makes from its case, or "nil".
private func styleName(_ s: Mirror.DisplayStyle?) -> String {
    guard let s = s else { return "nil" }
    switch s {
    case .struct: return "struct"
    case .class: return "class"
    case .enum: return "enum"
    case .tuple: return "tuple"
    case .optional: return "optional"
    case .collection: return "collection"
    case .dictionary: return "dictionary"
    case .set: return "set"
    default: return "other"
    }
}

func probe_Foundation_NSArray_t10_mirror_mutable(_ r: Recorder) {
    let a: NSArray = mstrs(["a", "b"])
    let m = a.customMirror
    r.record("children", m.children.count)
    r.record("style", styleName(m.displayStyle))
    r.record("labels", m.children.map { $0.label ?? "nil" })
    r.record("values", m.children.map { $0.value as? String } == (["a", "b"] as [String]).map { Optional($0) })
    r.record("subject_is_nsarray", m.subjectType == NSArray.self)
    r.record("subject_is_dynamic_type", m.subjectType == type(of: a))
    r.record("subject_is_nsmutablearray", m.subjectType == NSMutableArray.self)
}
