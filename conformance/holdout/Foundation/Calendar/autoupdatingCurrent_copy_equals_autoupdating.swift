// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_autoupdatingCurrent_copy_equals_autoupdating(_ r: Recorder) {
    let copy = Calendar.autoupdatingCurrent
    r.record("equal", copy == Calendar.autoupdatingCurrent)
    r.record("hashEqual", copy.hashValue == Calendar.autoupdatingCurrent.hashValue)
}
