// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Subdivision_subdivision_for(_ r: Recorder) {
    let f0: (Locale.Region) -> Locale.Subdivision = Locale.Subdivision.subdivision(for:); _ = f0
    r.record("compiled", true)
}
