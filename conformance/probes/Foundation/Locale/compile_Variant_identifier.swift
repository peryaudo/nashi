// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Variant_identifier(_ r: Recorder) {
    let p0: KeyPath<Locale.Variant, String> = \Locale.Variant.identifier; _ = p0
    r.record("compiled", true)
}
