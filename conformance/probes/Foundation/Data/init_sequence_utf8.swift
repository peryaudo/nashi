// SPDX-License-Identifier: Apache-2.0
// Interaction: a buffer made from the UTF-8 view of a string.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_sequence_utf8(_ r: Recorder) {
    let d = Data("h\u{E9}llo".utf8)
    r.record("bytes", Array(d))
}
