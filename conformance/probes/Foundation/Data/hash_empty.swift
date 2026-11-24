// SPDX-License-Identifier: Apache-2.0
// Boundary: two empty buffers hash alike.
import Foundation
import ProbeKit

func probe_Foundation_Data_hash_empty(_ r: Recorder) {
    r.record("sameHash", Data().hashValue == Data(count: 0).hashValue)
}
