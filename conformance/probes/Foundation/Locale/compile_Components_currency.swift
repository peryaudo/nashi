// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Components_currency(_ r: Recorder) {
    let p0: KeyPath<Locale.Components, Locale.Currency?> = \Locale.Components.currency; _ = p0
    r.record("compiled", true)
}
