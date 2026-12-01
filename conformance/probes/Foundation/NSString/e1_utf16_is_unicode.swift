// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e1_utf16_is_unicode(_ r: Recorder) {
    r.record("equal", NSUTF16StringEncoding == NSUnicodeStringEncoding)
}
