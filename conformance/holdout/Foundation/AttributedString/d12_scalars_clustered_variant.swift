// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d12_scalars_clustered_variant(_ r: Recorder) {
    let value = AttributedString("e\u{301}👩‍🚀")
    r.record("scalars", value.unicodeScalars.map { $0.value })
    r.record("reverse", value.unicodeScalars.reversed().map { $0.value })
}
