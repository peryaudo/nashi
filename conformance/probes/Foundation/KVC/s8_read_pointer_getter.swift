// SPDX-License-Identifier: Apache-2.0
// S8: an UnsafeMutableRawPointer property read by key through its getter.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var p: UnsafeMutableRawPointer? = nil
    var hooks: [String] = []

    override func value(forUndefinedKey key: String) -> Any? {
        hooks.append("undefined_key:" + key)
        return "undefined" as NSString
    }
}

func probe_Foundation_KVC_s8_read_pointer_getter(_ r: Recorder) {
    let memory = UnsafeMutableRawPointer.allocate(byteCount: 16, alignment: 8)
    memory.initializeMemory(as: UInt8.self, repeating: 0, count: 16)
    defer { memory.deallocate() }
    let initial = memory
    let o = Holder()
    o.p = initial
    let result = o.value(forKey: "p")
    r.record("hooks", o.hooks)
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
}
