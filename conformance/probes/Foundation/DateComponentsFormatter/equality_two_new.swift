// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_equality_two_new(_ r: Recorder) {
    let a = DateComponentsFormatter()
    let b = DateComponentsFormatter()
    r.record("equalNew", a.isEqual(b))
    r.record("equalSelf", a.isEqual(a))
    r.record("hashSelf", a.hash == a.hash)
    r.record("setCount", Set([a, a, b]).count)
}
