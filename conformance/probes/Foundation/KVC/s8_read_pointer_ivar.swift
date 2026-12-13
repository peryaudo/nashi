// SPDX-License-Identifier: Apache-2.0
// S8: an UnsafeMutableRawPointer ivar that has no accessor, read by key.
import Foundation
import ObjectiveC
import ProbeKit

private final class Log {
    var hooks: [String] = []
}

func probe_Foundation_KVC_s8_read_pointer_ivar(_ r: Recorder) {
    let memory = UnsafeMutableRawPointer.allocate(byteCount: 16, alignment: 8)
    memory.initializeMemory(as: UInt8.self, repeating: 0, count: 16)
    defer { memory.deallocate() }
    let initial = memory
    let log = Log()
    guard let cls = objc_allocateClassPair(NSObject.self, "NashiS8ReadPointerIvar", 0) else {
        r.record("has_class", false)
        return
    }
    let added = class_addIvar(
        cls, "p", MemoryLayout<UnsafeRawPointer>.size,
        UInt8(MemoryLayout<UnsafeRawPointer>.alignment.trailingZeroBitCount), "^v")
    let getHook: @convention(block) (AnyObject, NSString) -> AnyObject? = { _, key in
        log.hooks.append("undefined_key:" + (key as String))
        return "undefined" as NSString
    }
    class_addMethod(cls, NSSelectorFromString("valueForUndefinedKey:"), imp_implementationWithBlock(getHook), "@@:@")
    objc_registerClassPair(cls)
    guard added, let ivar = class_getInstanceVariable(cls, "p"),
          let o = class_createInstance(cls, 0) as? NSObject else {
        r.record("has_ivar", false)
        return
    }
    let slot = Unmanaged.passUnretained(o).toOpaque().advanced(by: ivar_getOffset(ivar))
        .assumingMemoryBound(to: UnsafeMutableRawPointer?.self)
    slot.pointee = initial
    let result = o.value(forKey: "p")
    r.record("hooks", log.hooks)
    r.record("is_nil", result == nil)
    r.record("is_value", result is NSValue)
    r.record("is_number", result is NSNumber)
    r.record("is_string", result is NSString)
    if let number = result as? NSNumber {
        r.record("objc_type", String(cString: number.objCType))
        r.record("is_initial", UInt(number.uintValue) == UInt(bitPattern: initial))
    } else if let value = result as? NSValue {
        r.record("objc_type", String(cString: value.objCType))
        var bits: UInt = 0
        value.getValue(&bits, size: MemoryLayout<UInt>.size)
        r.record("is_initial", bits == UInt(bitPattern: initial))
    } else if let string = result as? NSString {
        r.record("string", string as String)
    }
    withExtendedLifetime(o) {}
}
