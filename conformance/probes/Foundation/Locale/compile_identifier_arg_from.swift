// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_identifier_arg_from(_ r: Recorder) {
    let f0: (Locale.IdentifierType, String) -> String = Locale.identifier(_:from:); _ = f0
    r.record("compiled", true)
}
