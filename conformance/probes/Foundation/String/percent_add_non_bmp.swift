// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_non_bmp(_ r: Recorder) {
    r.record("value", "\u{1F600}".addingPercentEncoding(withAllowedCharacters: .urlPathAllowed))
}
