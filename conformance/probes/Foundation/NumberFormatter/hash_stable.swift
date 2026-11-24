// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_hash_stable(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    let first = f.hash
    let second = f.hashValue
    r.record("hashTwiceEqual", first == f.hash)
    r.record("hashValueTwiceEqual", second == f.hashValue)
}
