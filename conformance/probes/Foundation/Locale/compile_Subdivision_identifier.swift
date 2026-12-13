// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Subdivision_identifier(_ r: Recorder) {
    let p0: KeyPath<Locale.Subdivision, String> = \Locale.Subdivision.identifier; _ = p0
    r.record("compiled", true)
}
