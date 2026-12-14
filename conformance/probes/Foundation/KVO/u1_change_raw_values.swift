// SPDX-License-Identifier: Apache-2.0
// U1: the raw values of NSKeyValueChange.
import Foundation
import ProbeKit

func probe_Foundation_KVO_u1_change_raw_values(_ r: Recorder) {
    r.record("setting", Int(NSKeyValueChange.setting.rawValue))
    r.record("insertion", Int(NSKeyValueChange.insertion.rawValue))
    r.record("removal", Int(NSKeyValueChange.removal.rawValue))
    r.record("replacement", Int(NSKeyValueChange.replacement.rawValue))
}
