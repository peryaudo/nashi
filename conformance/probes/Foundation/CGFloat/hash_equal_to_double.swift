// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a CGFloat hashes as its native Double does.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_hash_equal_to_double(_ r: Recorder) {
    r.record("1.5", CGFloat(1.5).hashValue == Double(1.5).hashValue)
    r.record("0.1", CGFloat(0.1).hashValue == Double(0.1).hashValue)
}
