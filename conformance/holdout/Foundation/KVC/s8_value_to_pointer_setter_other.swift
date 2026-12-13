// SPDX-License-Identifier: Apache-2.0
// S8: a pointer-sized NSValue assigned to an UnsafeMutableRawPointer property through its setter.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var item: UnsafeMutableRawPointer? = nil
    var hooks: [String] = []

    override func setNilValueForKey(_ key: String) {
        hooks.append("nil_value:" + key)
    }

    override func setValue(_ value: Any?, forUndefinedKey key: String) {
        hooks.append("undefined_key:" + key)
    }
}

func probe_Foundation_KVC_s8_value_to_pointer_setter_other(_ r: Recorder) {
    let memory = UnsafeMutableRawPointer.allocate(byteCount: 16, alignment: 8)
    memory.initializeMemory(as: UInt8.self, repeating: 0, count: 16)
    defer { memory.deallocate() }
    let initial = memory
    let other = UnsafeMutableRawPointer.allocate(byteCount: 16, alignment: 8)
    other.initializeMemory(as: UInt8.self, repeating: 0, count: 16)
    defer { other.deallocate() }
    var new = other
    let input = NSValue(bytes: &new, objCType: "^v")
    let o = Holder()
    o.item = initial
    o.setValue(input, forKey: "item")
    let stored: UnsafeMutableRawPointer? = o.item
    r.record("hooks", o.hooks)
    r.record("unchanged", stored == initial)
    r.record("is_nil", stored == nil)
    r.record("is_new", stored == new)
}
