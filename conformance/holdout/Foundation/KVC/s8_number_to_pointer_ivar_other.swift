// SPDX-License-Identifier: Apache-2.0
// S8: an NSNumber assigned to an UnsafeMutableRawPointer ivar that has no accessor.
import Foundation
import ObjectiveC
import ProbeKit

private final class Log {
    var hooks: [String] = []
}

func probe_Foundation_KVC_s8_number_to_pointer_ivar_other(_ r: Recorder) {
    let memory = UnsafeMutableRawPointer.allocate(byteCount: 16, alignment: 8)
    memory.initializeMemory(as: UInt8.self, repeating: 0, count: 16)
    defer { memory.deallocate() }
    let initial = memory
    let input = NSNumber(value: 24)
    let log = Log()
    guard let cls = objc_allocateClassPair(NSObject.self, "NashiS8NumberToPointerIvarOther", 0) else {
        r.record("has_class", false)
        return
    }
    let added = class_addIvar(
        cls, "item", MemoryLayout<UnsafeRawPointer>.size,
        UInt8(MemoryLayout<UnsafeRawPointer>.alignment.trailingZeroBitCount), "^v")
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
    o.setValue(input, forKey: "item")
    r.record("hooks", log.hooks)
    r.record("unchanged", slot.pointee == initial)
    r.record("is_nil", slot.pointee == nil)
    r.record("is_number_bits", slot.pointee.map { UInt(bitPattern: $0) } == UInt(input.uintValue))
    withExtendedLifetime(o) {}
}
