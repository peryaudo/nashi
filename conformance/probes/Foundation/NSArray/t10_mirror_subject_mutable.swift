// SPDX-License-Identifier: Apache-2.0
// T10: customMirror of an NSMutableArray of two strings: which further public type subjectType is, since t10_mirror_mutable shows it is none of NSArray, the receiver's dynamic type and NSMutableArray: an Array of AnyObject, an Array of Any, NSObject, some class, some Collection (the type's name is never recorded).
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_t10_mirror_subject_mutable(_ r: Recorder) {
    let a: NSArray = mstrs(["a", "b"])
    let t = a.customMirror.subjectType
    r.record("subject_is_array_of_anyobject", t == [AnyObject].self)
    r.record("subject_is_array_of_any", t == [Any].self)
    r.record("subject_is_nsobject", t == NSObject.self)
    r.record("subject_is_class", t is AnyObject.Type)
    r.record("subject_is_collection", t is any Collection.Type)
}
