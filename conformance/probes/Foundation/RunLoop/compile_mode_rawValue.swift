// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_mode_rawValue(_ r: Recorder) {
    let path: KeyPath<RunLoop.Mode, String> = \RunLoop.Mode.rawValue
    _ = path
    r.record("compiled", true)
}
