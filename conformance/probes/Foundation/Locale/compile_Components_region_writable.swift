// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Components_region_writable(_ r: Recorder) {
    let path: WritableKeyPath<Locale.Components, Locale.Region?> = \Locale.Components.region
    _ = path
    r.record("compiled", true)
}
