// SPDX-License-Identifier: Apache-2.0
// N1: the raw values of the three notification names of Thread.
import Foundation
import ProbeKit

func probe_Foundation_Threading_n1_raw_values(_ r: Recorder) {
    r.record("NSThreadWillExit", NSNotification.Name.NSThreadWillExit.rawValue)
    r.record("NSWillBecomeMultiThreaded", NSNotification.Name.NSWillBecomeMultiThreaded.rawValue)
    r.record("NSDidBecomeSingleThreaded", NSNotification.Name.NSDidBecomeSingleThreaded.rawValue)
}
