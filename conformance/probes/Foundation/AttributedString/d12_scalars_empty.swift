// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d12_scalars_empty(_ r: Recorder) {
    let value = AttributedString("")
    r.record("scalars", value.unicodeScalars.map { $0.value })
    r.record("reverse", value.unicodeScalars.reversed().map { $0.value })
}
