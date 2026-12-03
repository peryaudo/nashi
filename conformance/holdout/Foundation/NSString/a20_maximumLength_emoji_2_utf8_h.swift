// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a20_maximumLength_emoji_2_utf8_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("length", ns("\u{1F601}").maximumLengthOfBytes(using: NSUTF8StringEncoding))
}
