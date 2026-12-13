// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Language_parent(_ r: Recorder) {
    let p0: KeyPath<Locale.Language, Locale.Language?> = \Locale.Language.parent; _ = p0
    r.record("compiled", true)
}
