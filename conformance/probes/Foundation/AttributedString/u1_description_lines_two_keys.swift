// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u1_description_lines_two_keys(_ r: Recorder) {
    let attributes = AttributeContainer().languageIdentifier("fr").replacementIndex(3)

    let value = AttributedString("sample", attributes: attributes)
    let lines = String(describing: value).split(separator: "\n", omittingEmptySubsequences: false)
    r.record("opening", lines.first.map(String.init))
    r.record("attributes", lines.dropFirst().dropLast().map(String.init).sorted())
    r.record("closing", lines.last.map(String.init))
}
