// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_collatorIdentifier(_ r: Recorder) {
    let p0: KeyPath<Locale, String?> = \Locale.collatorIdentifier; _ = p0
    r.record("compiled", true)
}
