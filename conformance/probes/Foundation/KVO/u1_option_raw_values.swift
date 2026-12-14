// SPDX-License-Identifier: Apache-2.0
// U1: the raw values of the four observing options.
import Foundation
import ProbeKit

func probe_Foundation_KVO_u1_option_raw_values(_ r: Recorder) {
    r.record("new", Int(NSKeyValueObservingOptions.new.rawValue))
    r.record("old", Int(NSKeyValueObservingOptions.old.rawValue))
    r.record("initial", Int(NSKeyValueObservingOptions.initial.rawValue))
    r.record("prior", Int(NSKeyValueObservingOptions.prior.rawValue))
}
