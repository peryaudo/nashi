// SPDX-License-Identifier: Apache-2.0
// S8: a pointer-sized NSValue assigned to a C string pointer property through its setter.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var c: UnsafeMutablePointer<CChar>? = nil
    var hooks: [String] = []

    override func setNilValueForKey(_ key: String) {
        hooks.append("nil_value:" + key)
    }

    override func setValue(_ value: Any?, forUndefinedKey key: String) {
        hooks.append("undefined_key:" + key)
    }
}

func probe_Foundation_KVC_s8_value_to_cstring_setter(_ r: Recorder) {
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
    let o = Holder()
    o.c = initial.assumingMemoryBound(to: CChar.self)
    o.setValue(input, forKey: "c")
    let stored: UnsafeMutableRawPointer? = o.c.map { UnsafeMutableRawPointer($0) }
    r.record("hooks", o.hooks)
    r.record("unchanged", stored == initial)
    r.record("is_nil", stored == nil)
    r.record("is_new", stored == new)
}
