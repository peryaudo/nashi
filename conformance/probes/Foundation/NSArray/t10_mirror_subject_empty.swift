// SPDX-License-Identifier: Apache-2.0
// T10: customMirror of an empty array: which further public type subjectType is, since t10_mirror_empty shows it is none of NSArray, the receiver's dynamic type and NSMutableArray: an Array of AnyObject, an Array of Any, NSObject, some class, some Collection (the type's name is never recorded).
import Foundation
import ProbeKit

func probe_Foundation_NSArray_t10_mirror_subject_empty(_ r: Recorder) {
    let a: NSArray = NSArray()
    let t = a.customMirror.subjectType
    r.record("subject_is_array_of_anyobject", t == [AnyObject].self)
    r.record("subject_is_array_of_any", t == [Any].self)
    r.record("subject_is_nsobject", t == NSObject.self)
    r.record("subject_is_class", t is AnyObject.Type)
    r.record("subject_is_collection", t is any Collection.Type)
}
