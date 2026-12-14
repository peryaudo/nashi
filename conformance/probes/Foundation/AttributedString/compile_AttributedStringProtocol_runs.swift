// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.runs.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_runs(_ r: Recorder) {
    func check<T: AttributedStringProtocol>(_ x: T) -> AttributedString.Runs {
        x.runs
    }
    r.record("compiled", true)
}
