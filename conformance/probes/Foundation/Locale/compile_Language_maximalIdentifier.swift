// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Language_maximalIdentifier(_ r: Recorder) {
    let p0: KeyPath<Locale.Language, String> = \Locale.Language.maximalIdentifier; _ = p0
    r.record("compiled", true)
}
