// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_k2_cchar_is_int8(_ r: Recorder) {
    let n = NSNumber(value: Int8(1))
    r.record("int8ValueIsInt8", type(of: n.int8Value) == Int8.self)
    r.record("ccharIsInt8", CChar.self == Int8.self)
    r.record("int8Value", String(n.int8Value))
}
