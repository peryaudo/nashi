// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_canonicalIdentifier_from(_ r: Recorder) {
    let f0: (String) -> String = Locale.canonicalIdentifier(from:); _ = f0
    r.record("compiled", true)
}
