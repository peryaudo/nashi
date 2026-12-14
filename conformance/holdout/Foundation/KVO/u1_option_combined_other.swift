// SPDX-License-Identifier: Apache-2.0
// Raw value of another combination of options.
import Foundation
import ProbeKit

func probe_Foundation_KVO_u1_option_combined_other(_ r: Recorder) {
    let pair: NSKeyValueObservingOptions = [.initial, .prior]
    r.record("raw", Int(pair.rawValue))
    r.record("has_initial", pair.contains(.initial))
    r.record("has_new", pair.contains(.new))
}
