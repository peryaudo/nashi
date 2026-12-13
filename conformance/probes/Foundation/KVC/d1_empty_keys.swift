// SPDX-License-Identifier: Apache-2.0
// D1: dictionaryWithValues(forKeys:) of no keys.
import Foundation
import ProbeKit

private final class Bt: NSObject {
    @objc var s: String = "x"
    @objc var o: String? = nil
    @objc var i: Int = 1
}

func probe_Foundation_KVC_d1_empty_keys(_ r: Recorder) {
    r.record("count", Bt().dictionaryWithValues(forKeys: []).count)
}
