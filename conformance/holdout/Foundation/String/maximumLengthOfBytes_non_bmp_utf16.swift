// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_maximumLengthOfBytes_non_bmp_utf16(_ r: Recorder) {
    r.record("utf16", "\u{1F680}\u{1F680}".maximumLengthOfBytes(using: .utf16))
    r.record("utf32", "\u{1F680}\u{1F680}".maximumLengthOfBytes(using: .utf32))
}
