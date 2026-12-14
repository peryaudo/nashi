// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_k_persistence_values(_ r: Recorder) {
    r.record("none", URLCredential.Persistence.none.rawValue)
    r.record("forSession", URLCredential.Persistence.forSession.rawValue)
    r.record("permanent", URLCredential.Persistence.permanent.rawValue)
    r.record("synchronizable", URLCredential.Persistence.synchronizable.rawValue)
}
