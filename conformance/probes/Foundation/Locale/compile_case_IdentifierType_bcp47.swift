// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_case_IdentifierType_bcp47(_ r: Recorder) {
    let c0: Locale.IdentifierType = .bcp47; _ = c0
    r.record("compiled", true)
}
