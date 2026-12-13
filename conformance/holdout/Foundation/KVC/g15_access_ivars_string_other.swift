// SPDX-License-Identifier: Apache-2.0
// G15: accessInstanceVariablesDirectly on strings made by other initializers.
import Foundation
import ProbeKit

func probe_Foundation_KVC_g15_access_ivars_string_other(_ r: Recorder) {
    let units: [unichar] = [0x78, 0x79, 0x7A, 0x4E00]
    let made = units.withUnsafeBufferPointer { NSString(characters: $0.baseAddress!, length: $0.count) }
    let copied = NSString(string: String(repeating: "k9", count: 20))
    let changed = NSMutableString(capacity: 16)
    changed.append("pq")
    r.record("characters", type(of: made).accessInstanceVariablesDirectly)
    r.record("copied", type(of: copied).accessInstanceVariablesDirectly)
    r.record("appended", type(of: changed).accessInstanceVariablesDirectly)
}
