// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a20_maximumLength_abc_utf16le(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("length", ns("abc").maximumLengthOfBytes(using: NSUTF16LittleEndianStringEncoding))
}
