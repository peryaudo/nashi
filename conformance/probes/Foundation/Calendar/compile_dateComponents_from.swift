// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_dateComponents_from(_ r: Recorder) {
    let function: (Calendar) -> (Set<Calendar.Component>, Date) -> DateComponents = Calendar.dateComponents(_:from:)
    _ = function
    r.record("compiled", true)
}
