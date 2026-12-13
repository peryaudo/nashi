// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_identifier_arg(_ r: Recorder) {
    let f0: (Locale) -> (Locale.IdentifierType) -> String = Locale.identifier(_:); _ = f0
    r.record("compiled", true)
}
