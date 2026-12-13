// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSLocale_localeIdentifier(_ r: Recorder) {
    let f: (NSLocale) -> String = { $0.localeIdentifier }; _ = f
    r.record("compiled", true)
}
