// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_dateComponents_from_to_components(_ r: Recorder) {
    let function: (Calendar) -> (Set<Calendar.Component>, DateComponents, DateComponents) -> DateComponents = Calendar.dateComponents(_:from:to:)
    _ = function
    r.record("compiled", true)
}
