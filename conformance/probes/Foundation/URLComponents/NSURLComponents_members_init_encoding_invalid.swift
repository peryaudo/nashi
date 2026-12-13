// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_init_encoding_invalid(_ r: Recorder) {
    r.record("plain", NSURLComponents(string: "a b") == nil)
    let o = NSURLComponents(string: "a b", encodingInvalidCharacters: true)
    r.record("encoded", o == nil)
    r.record("percentEncodedPath", o?.percentEncodedPath)
}
