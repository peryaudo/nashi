// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_k_persistence_invalid_neighbor(_ r: Recorder) {
    r.record("initializes", URLCredential.Persistence(rawValue: UInt.max - 1) != nil)
}
