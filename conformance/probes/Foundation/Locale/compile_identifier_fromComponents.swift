// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_identifier_fromComponents(_ r: Recorder) {
    let f0: ([String : String]) -> String = Locale.identifier(fromComponents:); _ = f0
    r.record("compiled", true)
}
