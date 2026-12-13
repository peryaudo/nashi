// SPDX-License-Identifier: Apache-2.0
// S8: an NSNumber assigned to a C string pointer property through its setter.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var item: UnsafeMutablePointer<CChar>? = nil
    var hooks: [String] = []

    override func setNilValueForKey(_ key: String) {
        hooks.append("nil_value:" + key)
    }

    override func setValue(_ value: Any?, forUndefinedKey key: String) {
        hooks.append("undefined_key:" + key)
    }
}

func probe_Foundation_KVC_s8_number_to_cstring_setter_other(_ r: Recorder) {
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
    let input = NSNumber(value: 24)
    let o = Holder()
    o.item = initial.assumingMemoryBound(to: CChar.self)
    o.setValue(input, forKey: "item")
    let stored: UnsafeMutableRawPointer? = o.item.map { UnsafeMutableRawPointer($0) }
    r.record("hooks", o.hooks)
    r.record("unchanged", stored == initial)
    r.record("is_nil", stored == nil)
    r.record("is_number_bits", stored.map { UInt(bitPattern: $0) } == UInt(input.uintValue))
}
