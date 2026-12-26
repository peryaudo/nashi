// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_conformances_CTRun(_ r: Recorder) {
    func need<T: Equatable & Hashable>(_: T.Type) {}
    need(CTRun.self)
    r.record("compiled", true)
}
