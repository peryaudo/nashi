// SPDX-License-Identifier: Apache-2.0
// G4, T2: reading and writing the key `storage` on an NSValue that boxes a range.
import Foundation
import ObjectiveC
import ProbeKit

nonisolated(unsafe) private var missed: [String] = []

private let getHook: @convention(c) (AnyObject, Selector, NSString) -> AnyObject? = { _, _, key in
    missed.append("get:" + (key as String))
    return nil
}
private let setHook: @convention(c) (AnyObject, Selector, AnyObject?, NSString) -> Void = { _, _, _, key in
    missed.append("set:" + (key as String))
}

func probe_Foundation_KVC_g4_range_value_storage_other(_ r: Recorder) {
    missed = []
    let v = NSValue(range: NSRange(location: 7654321, length: 1234567))
    // The hooks go on a subclass of this one object's class, so no other value changes.
    guard let original = object_getClass(v),
          let cls = objc_allocateClassPair(original, "NashiG4RangeValueStorageOther", 0) else {
        r.record("has_class", false)
        return
    }
    class_addMethod(cls, NSSelectorFromString("valueForUndefinedKey:"), unsafeBitCast(getHook, to: IMP.self), "@@:@")
    class_addMethod(cls, NSSelectorFromString("setValue:forUndefinedKey:"), unsafeBitCast(setHook, to: IMP.self), "v@:@@")
    objc_registerClassPair(cls)
    object_setClass(v, cls)
    let read = v.value(forKey: "storage")
    r.record("read_nil", read == nil)
    r.record("read_calls", missed)
    missed = []
    v.setValue(NSNumber(value: 11), forKey: "storage")
    r.record("write_calls", missed)
    r.record("location", v.rangeValue.location)
    r.record("length", v.rangeValue.length)
    object_setClass(v, original)
    withExtendedLifetime(v) {}
}
