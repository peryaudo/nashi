// SPDX-License-Identifier: Apache-2.0
// U2: NSKeyValueChange(rawValue:) over the values around its cases.
import Foundation
import ProbeKit

func probe_Foundation_KVO_u2_change_init_raw(_ r: Recorder) {
    for n in 0...6 {
        let k = NSKeyValueChange(rawValue: UInt(n))
        var name = "nil"
        if k == .setting { name = "setting" }
        if k == .insertion { name = "insertion" }
        if k == .removal { name = "removal" }
        if k == .replacement { name = "replacement" }
        if k != nil && name == "nil" { name = "unnamed" }
        r.record("raw_\(n)", name)
    }
}
