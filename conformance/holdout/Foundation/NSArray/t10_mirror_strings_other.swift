// SPDX-License-Identifier: Apache-2.0
// T10: customMirror of the strings p, q: children, display style, labels, values, subject type.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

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

func probe_Foundation_NSArray_t10_mirror_strings_other(_ r: Recorder) {
    let a: NSArray = strs(["p", "q"])
    let m = a.customMirror
    r.record("children", m.children.count)
    r.record("style", styleName(m.displayStyle))
    r.record("labels", m.children.map { $0.label ?? "nil" })
    r.record("values", m.children.map { $0.value as? String } == ["p", "q"].map { Optional($0) })
    r.record("subject_is_nsarray", m.subjectType == NSArray.self)
    r.record("subject_is_dynamic_type", m.subjectType == type(of: a))
    r.record("subject_is_nsmutablearray", m.subjectType == NSMutableArray.self)
    r.record("subject_is_array_of_anyobject", m.subjectType == [AnyObject].self)
    r.record("subject_is_array_of_any", m.subjectType == [Any].self)
    r.record("subject_is_nsobject", m.subjectType == NSObject.self)
    r.record("subject_is_class", m.subjectType is AnyObject.Type)
    r.record("subject_is_collection", m.subjectType is any Collection.Type)
}
