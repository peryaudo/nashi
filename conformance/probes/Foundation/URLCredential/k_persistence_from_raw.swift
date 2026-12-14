// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_k_persistence_from_raw(_ r: Recorder) {
    for input: UInt in [0, 1, 2, 3, 4, UInt.max] {
        let value = URLCredential.Persistence(rawValue: input)
        let name: String?
        switch value {
        case .some(.none): name = "none"
        case .some(.forSession): name = "forSession"
        case .some(.permanent): name = "permanent"
        case .some(.synchronizable): name = "synchronizable"
        case .none: name = nil
        @unknown default: name = "unknown"
        }
        r.record(String(input), name)
    }
}
