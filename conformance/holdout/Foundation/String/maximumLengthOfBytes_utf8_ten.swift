// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_maximumLengthOfBytes_utf8_ten(_ r: Recorder) {
    r.record("value", "0123456789".maximumLengthOfBytes(using: .utf8))
}
