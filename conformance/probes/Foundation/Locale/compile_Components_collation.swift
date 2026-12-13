// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Components_collation(_ r: Recorder) {
    let p0: KeyPath<Locale.Components, Locale.Collation?> = \Locale.Components.collation; _ = p0
    r.record("compiled", true)
}
