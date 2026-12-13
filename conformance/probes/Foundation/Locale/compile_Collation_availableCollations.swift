// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Collation_availableCollations(_ r: Recorder) {
    let v0: [Locale.Collation] = Locale.Collation.availableCollations; _ = v0
    r.record("compiled", true)
}
