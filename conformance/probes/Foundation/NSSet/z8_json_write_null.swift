// SPDX-License-Identifier: Apache-2.0
// Z8: JSONSerialization.data(withJSONObject: [NSNull()]) as a string.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z8_json_write_null(_ r: Recorder) {
    let d = try? JSONSerialization.data(withJSONObject: [NSNull()])
    r.record("text", d.map { String(decoding: $0, as: UTF8.self) })
}
