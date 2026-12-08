// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_hash_equal_to_double_other(_ r: Recorder) {
    r.record("1e300", CGFloat(1e300).hashValue == Double(1e300).hashValue)
    r.record("-7", CGFloat(-7).hashValue == Double(-7).hashValue)
}
