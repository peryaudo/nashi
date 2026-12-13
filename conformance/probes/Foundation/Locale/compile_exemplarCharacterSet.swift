// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_exemplarCharacterSet(_ r: Recorder) {
    let p0: KeyPath<Locale, CharacterSet?> = \Locale.exemplarCharacterSet; _ = p0
    r.record("compiled", true)
}
