// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a20_maximumLength_emoji_utf32le(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("length", ns("\u{1F600}").maximumLengthOfBytes(using: NSUTF32LittleEndianStringEncoding))
}
