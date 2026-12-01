// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_k6_localizedDescription_concrete_and_existential_E: Error {
    case a
}

func probe_Foundation_NSError_k6_localizedDescription_concrete_and_existential(_ r: Recorder) {
    let value = PE_k6_localizedDescription_concrete_and_existential_E.a
    let existential: any Error = value
    let concrete = value.localizedDescription
    let boxed = existential.localizedDescription
    r.record("concrete", concrete)
    r.record("existential", boxed)
    r.record("equal", concrete == boxed)
}
