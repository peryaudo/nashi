// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_dateComponents_in(_ r: Recorder) {
    let function: (Calendar) -> (TimeZone, Date) -> DateComponents = Calendar.dateComponents(in:from:)
    _ = function
    r.record("compiled", true)
}
