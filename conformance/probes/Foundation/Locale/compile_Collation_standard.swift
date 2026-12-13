// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Collation_standard(_ r: Recorder) {
    let v0: Locale.Collation = Locale.Collation.standard; _ = v0
    r.record("compiled", true)
}
