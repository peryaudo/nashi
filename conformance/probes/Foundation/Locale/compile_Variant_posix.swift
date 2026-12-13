// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Variant_posix(_ r: Recorder) {
    let v0: Locale.Variant = Locale.Variant.posix; _ = v0
    r.record("compiled", true)
}
