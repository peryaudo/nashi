// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_k2_cchar_argument_negative(_ r: Recorder) {
    let c: CChar = -3
    let n = NSNumber(value: c)
    r.record("int8Value", String(n.int8Value))
    r.record("intValue", String(n.intValue))
    r.record("stringValue", n.stringValue)
}
