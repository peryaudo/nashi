// SPDX-License-Identifier: Apache-2.0
// A change key made from a raw string equals the constant with that string.
import Foundation
import ProbeKit

func probe_Foundation_KVO_u2_change_key_init_raw(_ r: Recorder) {
    let k = NSKeyValueChangeKey(rawValue: NSKeyValueChangeKey.newKey.rawValue)
    r.record("equals_new", k == .newKey)
    r.record("equals_old", k == .oldKey)
    r.record("empty_raw", NSKeyValueChangeKey(rawValue: "").rawValue)
    r.record("empty_equals_kind", NSKeyValueChangeKey(rawValue: "") == .kindKey)
    let d: [NSKeyValueChangeKey: Int] = [.newKey: 1, .oldKey: 2]
    r.record("lookup", d[k])
}
