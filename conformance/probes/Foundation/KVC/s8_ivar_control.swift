// SPDX-License-Identifier: Apache-2.0
// S8: control, an integer ivar with no accessor on a runtime-built class.
import Foundation
import ObjectiveC
import ProbeKit

private final class Log {
    var hooks: [String] = []
}

func probe_Foundation_KVC_s8_ivar_control(_ r: Recorder) {
    let log = Log()
    guard let cls = objc_allocateClassPair(NSObject.self, "NashiS8IvarControl", 0) else {
        r.record("has_class", false)
        return
    }
    let added = class_addIvar(
        cls, "n", MemoryLayout<Int>.size,
        UInt8(MemoryLayout<Int>.alignment.trailingZeroBitCount), "q")
    let nilHook: @convention(block) (AnyObject, NSString) -> Void = { _, key in
        log.hooks.append("nil_value:" + (key as String))
    }
    let setHook: @convention(block) (AnyObject, AnyObject?, NSString) -> Void = { _, _, key in
        log.hooks.append("undefined_key:" + (key as String))
    }
    class_addMethod(cls, NSSelectorFromString("setNilValueForKey:"), imp_implementationWithBlock(nilHook), "v@:@")
    class_addMethod(cls, NSSelectorFromString("setValue:forUndefinedKey:"), imp_implementationWithBlock(setHook), "v@:@@")
    let getHook: @convention(block) (AnyObject, NSString) -> AnyObject? = { _, key in
        log.hooks.append("undefined_key:" + (key as String))
        return "undefined" as NSString
    }
    class_addMethod(cls, NSSelectorFromString("valueForUndefinedKey:"), imp_implementationWithBlock(getHook), "@@:@")
    objc_registerClassPair(cls)
    guard added, let ivar = class_getInstanceVariable(cls, "n"),
          let o = class_createInstance(cls, 0) as? NSObject else {
        r.record("has_ivar", false)
        return
    }
    let slot = Unmanaged.passUnretained(o).toOpaque().advanced(by: ivar_getOffset(ivar))
        .assumingMemoryBound(to: Int.self)
    slot.pointee = 31
    let read = o.value(forKey: "n") as? NSNumber
    r.record("read", read?.intValue)
    o.setValue(NSNumber(value: 47), forKey: "n")
    r.record("written", slot.pointee)
    r.record("hooks", log.hooks)
    withExtendedLifetime(o) {}
}
