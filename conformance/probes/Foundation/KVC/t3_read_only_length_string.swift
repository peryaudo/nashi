// SPDX-License-Identifier: Apache-2.0
// T2, T3: assignment to the read-only length of a built-in NSString.
import Foundation
import ObjectiveC
import ProbeKit

nonisolated(unsafe) private var missed: [String] = []

private let setHook: @convention(c) (AnyObject, Selector, AnyObject?, NSString) -> Void = { _, _, _, key in
    missed.append(key as String)
}

func probe_Foundation_KVC_t3_read_only_length_string(_ r: Recorder) {
    missed = []
    let units = [unichar](repeating: 0x3042, count: 40)
    let s = units.withUnsafeBufferPointer { NSString(characters: $0.baseAddress!, length: $0.count) }
    // The hook goes on a subclass of this one object's class, so no other string changes.
    guard let original = object_getClass(s),
          let cls = objc_allocateClassPair(original, "NashiT3StringLength", 0) else {
        r.record("has_class", false)
        return
    }
    class_addMethod(cls, NSSelectorFromString("setValue:forUndefinedKey:"), unsafeBitCast(setHook, to: IMP.self), "v@:@@")
    objc_registerClassPair(cls)
    let before = s.length
    object_setClass(s, cls)
    s.setValue(NSNumber(value: 3), forKey: "length")
    let after = s.length
    object_setClass(s, original)
    r.record("undefined", missed)
    r.record("before", before)
    r.record("after", after)
}
