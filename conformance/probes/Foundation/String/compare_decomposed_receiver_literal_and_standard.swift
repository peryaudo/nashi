// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_decomposed_receiver_literal_and_standard(_ r: Recorder) {
    r.record("standard", "o\u{302}".compare("\u{F4}").rawValue)
    r.record("literal", "o\u{302}".compare("\u{F4}", options: .literal).rawValue)
}
