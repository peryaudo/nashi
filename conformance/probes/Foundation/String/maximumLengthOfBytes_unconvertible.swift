// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_maximumLengthOfBytes_unconvertible(_ r: Recorder) {
    r.record("ascii", "\u{3042}\u{3044}".maximumLengthOfBytes(using: .ascii))
}
