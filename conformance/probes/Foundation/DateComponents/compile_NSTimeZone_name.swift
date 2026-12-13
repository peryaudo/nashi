// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSTimeZone_name(_ r: Recorder) {
    let f: (NSTimeZone) -> String = { $0.name }; _ = f
    r.record("compiled", true)
}
