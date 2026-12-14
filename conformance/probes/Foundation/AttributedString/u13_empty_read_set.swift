// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u13_empty_read_set(_ r: Recorder) {
    var value = AttributedString("", attributes: .languageIdentifier("en"))
    value.setAttributes(.languageIdentifier("ja"))
    r.record("language", value.languageIdentifier)
}
