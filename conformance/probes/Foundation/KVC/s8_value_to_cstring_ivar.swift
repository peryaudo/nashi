// SPDX-License-Identifier: Apache-2.0
// S8: a pointer-sized NSValue assigned to a C string pointer ivar that has no accessor.
import Foundation
import ObjectiveC
import ProbeKit

private final class Log {
    var hooks: [String] = []
}

func probe_Foundation_KVC_s8_value_to_cstring_ivar(_ r: Recorder) {
    let memory = UnsafeMutableRawPointer.allocate(byteCount: 16, alignment: 8)
    memory.initializeMemory(as: UInt8.self, repeating: 0, count: 16)
    defer { memory.deallocate() }
    memory.storeBytes(of: 97, toByteOffset: 0, as: UInt8.self)
    memory.storeBytes(of: 98, toByteOffset: 1, as: UInt8.self)
    memory.storeBytes(of: 99, toByteOffset: 2, as: UInt8.self)
    let initial = memory
    let other = UnsafeMutableRawPointer.allocate(byteCount: 16, alignment: 8)
    other.initializeMemory(as: UInt8.self, repeating: 0, count: 16)
    defer { other.deallocate() }
    var new = other
    let input = NSValue(bytes: &new, objCType: "*")
    let log = Log()
    guard let cls = objc_allocateClassPair(NSObject.self, "NashiS8ValueToCstringIvar", 0) else {
        r.record("has_class", false)
        return
    }
    let added = class_addIvar(
        cls, "c", MemoryLayout<UnsafeRawPointer>.size,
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
    guard added, let ivar = class_getInstanceVariable(cls, "c"),
          let o = class_createInstance(cls, 0) as? NSObject else {
        r.record("has_ivar", false)
        return
    }
    let slot = Unmanaged.passUnretained(o).toOpaque().advanced(by: ivar_getOffset(ivar))
        .assumingMemoryBound(to: UnsafeMutableRawPointer?.self)
    slot.pointee = initial
    o.setValue(input, forKey: "c")
    r.record("hooks", log.hooks)
    r.record("unchanged", slot.pointee == initial)
    r.record("is_nil", slot.pointee == nil)
    r.record("is_new", slot.pointee == new)
    withExtendedLifetime(o) {}
}
