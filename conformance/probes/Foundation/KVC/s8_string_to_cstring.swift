// SPDX-License-Identifier: Apache-2.0
// S8: a C string setter given an NSString. The pointer is only compared.
import Foundation
import ProbeKit

private final class CStringHolder: NSObject {
    @objc var c: UnsafeMutablePointer<CChar>? = nil
    var undefined: [String] = []

    override func setValue(_ value: Any?, forUndefinedKey key: String) {
        undefined.append(key)
    }
}

func probe_Foundation_KVC_s8_string_to_cstring(_ r: Recorder) {
    let memory = UnsafeMutablePointer<CChar>.allocate(capacity: 4)
    memory.initialize(repeating: 0, count: 4)
    let o = CStringHolder()
    o.c = memory
    let text: NSString = "a string that is too long to be tagged"
    o.setValue(text, forKey: "c")
    r.record("undefined_keys", o.undefined)
    r.record("unchanged", o.c == memory)
    r.record("is_nil", o.c == nil)
    withExtendedLifetime(text) {}
    memory.deallocate()
}
