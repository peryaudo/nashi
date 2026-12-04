// SPDX-License-Identifier: Apache-2.0
// X1: allowsKeyedCoding of NSCoder().
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_x1_nscoder(_ r: Recorder) {
    r.record("allows_keyed_coding", NSCoder().allowsKeyedCoding)
}
