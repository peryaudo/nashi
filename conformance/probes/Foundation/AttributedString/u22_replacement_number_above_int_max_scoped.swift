// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u22_replacement_number_above_int_max_scoped(_ r: Recorder) {
    let object: [NSAttributedString.Key: Any] = [
        .init("NSReplacementIndex"): NSNumber(value: UInt64(Int.max) + 1)
    ]
    do {
        let container = try AttributeContainer(object, including: AttributeScopes.FoundationAttributes.self)
        r.record("integer", container.replacementIndex)
        r.record("threw", false)
    } catch {
        let failure = error as NSError
        r.record("threw", true)
        r.record("domain", failure.domain)
        r.record("code", failure.code)
    }
}
