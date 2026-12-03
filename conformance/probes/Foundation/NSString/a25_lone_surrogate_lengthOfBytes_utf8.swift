// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a25_lone_surrogate_lengthOfBytes_utf8(_ r: Recorder) {
    func fromu(_ u: [UInt16]) -> NSString { NSString(characters: u, length: u.count) }
    r.record("length", fromu([0x61, 0xD800, 0x62]).lengthOfBytes(using: NSUTF8StringEncoding))
}
