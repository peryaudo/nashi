// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_k3_localizederror_only_E: LocalizedError {
    case a
}

func probe_Foundation_NSError_k3_localizederror_only(_ r: Recorder) {
    r.record("errorDescription_is_nil", PE_k3_localizederror_only_E.a.errorDescription == nil)
}
