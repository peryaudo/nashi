// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_DateComponents_value_for(_ r: Recorder) {
    let f: (DateComponents) -> (Calendar.Component) -> Int? = DateComponents.value(for:)
    _ = f
    r.record("compiled", true)
}
