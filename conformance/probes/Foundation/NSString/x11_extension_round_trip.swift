// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x11_extension_round_trip(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let receivers = ["a", "/tmp/a.b"]
    let appended = receivers.map { ns($0).appendingPathExtension("txt") ?? "<nil>" }
    r.record("appended", appended)
    r.record("pathExtension", appended.map { ns($0).pathExtension })
    r.record("deletingPathExtension", appended.map { ns($0).deletingPathExtension })
}
