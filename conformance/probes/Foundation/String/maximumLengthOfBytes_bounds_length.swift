// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_maximumLengthOfBytes_bounds_length(_ r: Recorder) {
    let samples = ["abc", "\u{E9}\u{20AC}", "\u{1F600}x", ""]
    r.record("utf8", samples.map { $0.maximumLengthOfBytes(using: .utf8) >= $0.lengthOfBytes(using: .utf8) })
    r.record("utf16", samples.map { $0.maximumLengthOfBytes(using: .utf16) >= $0.lengthOfBytes(using: .utf16) })
}
