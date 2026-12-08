// SPDX-License-Identifier: Apache-2.0
// S2: length of "abcdef".
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_s2_length_ascii(_ r: Recorder) {
    r.record("length", NSAttributedString(string: "abcdef").length)
}
