// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Components_subdivision(_ r: Recorder) {
    let p0: KeyPath<Locale.Components, Locale.Subdivision?> = \Locale.Components.subdivision; _ = p0
    r.record("compiled", true)
}
