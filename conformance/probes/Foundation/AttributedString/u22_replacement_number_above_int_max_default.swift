// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u22_replacement_number_above_int_max_default(_ r: Recorder) {
    let object: [NSAttributedString.Key: Any] = [
        .init("NSReplacementIndex"): NSNumber(value: UInt64(Int.max) + 1)
    ]
    let container = AttributeContainer(object)
    r.record("integer", container.replacementIndex)
}
