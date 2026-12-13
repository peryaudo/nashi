// SPDX-License-Identifier: Apache-2.0
// G15, G4, T2: an accessorless integer ivar added by a subclass of NSMutableString.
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

func probe_Foundation_KVC_g15_subclass_ivar_mutable_string(_ r: Recorder) {
    missed = []
    guard let cls = objc_allocateClassPair(NSMutableString.self, "NashiG15MutableStringIvar", 0) else {
        r.record("has_class", false)
        return
    }
    let added = class_addIvar(
        cls, "m", MemoryLayout<Int>.size,
        UInt8(MemoryLayout<Int>.alignment.trailingZeroBitCount), "q")
    class_addMethod(cls, NSSelectorFromString("valueForUndefinedKey:"), unsafeBitCast(getHook, to: IMP.self), "@@:@")
    class_addMethod(cls, NSSelectorFromString("setValue:forUndefinedKey:"), unsafeBitCast(setHook, to: IMP.self), "v@:@@")
    objc_registerClassPair(cls)
    guard added, let ivar = class_getInstanceVariable(cls, "m"),
          let o = class_createInstance(cls, 0) as? NSObject else {
        r.record("has_ivar", false)
        return
    }
    let slot = Unmanaged.passUnretained(o).toOpaque().advanced(by: ivar_getOffset(ivar))
        .assumingMemoryBound(to: Int.self)
    slot.pointee = -5
    r.record("direct", (cls as? NSObject.Type)?.accessInstanceVariablesDirectly)
    r.record("read", (o.value(forKey: "m") as? NSNumber)?.intValue)
    o.setValue(NSNumber(value: 12), forKey: "m")
    r.record("written", slot.pointee)
    r.record("undefined", missed)
    withExtendedLifetime(o) {}
}
