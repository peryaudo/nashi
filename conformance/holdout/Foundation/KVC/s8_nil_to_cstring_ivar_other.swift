// SPDX-License-Identifier: Apache-2.0
// S8: nil assigned to a C string pointer ivar that has no accessor.
import Foundation
import ObjectiveC
import ProbeKit

private final class Log {
    var hooks: [String] = []
}

func probe_Foundation_KVC_s8_nil_to_cstring_ivar_other(_ r: Recorder) {
    let memory = UnsafeMutableRawPointer.allocate(byteCount: 16, alignment: 8)
    memory.initializeMemory(as: UInt8.self, repeating: 0, count: 16)
    defer { memory.deallocate() }
    memory.storeBytes(of: 104, toByteOffset: 0, as: UInt8.self)
    memory.storeBytes(of: 111, toByteOffset: 1, as: UInt8.self)
    memory.storeBytes(of: 108, toByteOffset: 2, as: UInt8.self)
    memory.storeBytes(of: 100, toByteOffset: 3, as: UInt8.self)
    memory.storeBytes(of: 111, toByteOffset: 4, as: UInt8.self)
    memory.storeBytes(of: 117, toByteOffset: 5, as: UInt8.self)
    memory.storeBytes(of: 116, toByteOffset: 6, as: UInt8.self)
    let initial = memory
    let log = Log()
    guard let cls = objc_allocateClassPair(NSObject.self, "NashiS8NilToCstringIvarOther", 0) else {
        r.record("has_class", false)
        return
    }
    let added = class_addIvar(
        cls, "item", MemoryLayout<UnsafeRawPointer>.size,
        UInt8(MemoryLayout<UnsafeRawPointer>.alignment.trailingZeroBitCount), "*")
    let nilHook: @convention(block) (AnyObject, NSString) -> Void = { _, key in
        log.hooks.append("nil_value:" + (key as String))
    }
    let setHook: @convention(block) (AnyObject, AnyObject?, NSString) -> Void = { _, _, key in
        log.hooks.append("undefined_key:" + (key as String))
    }
    class_addMethod(cls, NSSelectorFromString("setNilValueForKey:"), imp_implementationWithBlock(nilHook), "v@:@")
    class_addMethod(cls, NSSelectorFromString("setValue:forUndefinedKey:"), imp_implementationWithBlock(setHook), "v@:@@")
    objc_registerClassPair(cls)
    guard added, let ivar = class_getInstanceVariable(cls, "item"),
          let o = class_createInstance(cls, 0) as? NSObject else {
        r.record("has_ivar", false)
        return
    }
    let slot = Unmanaged.passUnretained(o).toOpaque().advanced(by: ivar_getOffset(ivar))
        .assumingMemoryBound(to: UnsafeMutableRawPointer?.self)
    slot.pointee = initial
    o.setValue(nil, forKey: "item")
    r.record("hooks", log.hooks)
    r.record("unchanged", slot.pointee == initial)
    r.record("is_nil", slot.pointee == nil)
    withExtendedLifetime(o) {}
}
