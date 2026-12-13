// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Components_variant(_ r: Recorder) {
    let p0: KeyPath<Locale.Components, Locale.Variant?> = \Locale.Components.variant; _ = p0
    r.record("compiled", true)
}
