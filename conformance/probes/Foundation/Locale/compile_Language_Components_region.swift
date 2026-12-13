// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Language_Components_region(_ r: Recorder) {
    let p0: KeyPath<Locale.Language.Components, Locale.Region?> = \Locale.Language.Components.region; _ = p0
    r.record("compiled", true)
}
