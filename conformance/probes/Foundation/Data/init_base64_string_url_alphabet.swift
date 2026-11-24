// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the characters - and _ of the URL alphabet are accepted.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_base64_string_url_alphabet(_ r: Recorder) {
    let standard = Data(base64Encoded: "+/+/")
    let url = Data(base64Encoded: "-_-_")
    r.record("standard", standard.map { Array($0) })
    r.record("urlIsNil", url == nil)
    r.record("url", url.map { Array($0) })
}
