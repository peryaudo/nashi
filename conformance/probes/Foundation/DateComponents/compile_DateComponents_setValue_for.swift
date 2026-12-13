// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_DateComponents_setValue_for(_ r: Recorder) {
    let f: (inout DateComponents) -> (Int?, Calendar.Component) -> Void = DateComponents.setValue(_:for:)
    _ = f
    r.record("compiled", true)
}
