// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u1_description_lines_five_keys(_ r: Recorder) {
    let url = URL(string: "https://example.test/image")!
    let attributes = AttributeContainer().link(url).imageURL(url)
        .alternateDescription("image").replacementIndex(2).languageIdentifier("en")

    let value = AttributedString("sample", attributes: attributes)
    let lines = String(describing: value).split(separator: "\n", omittingEmptySubsequences: false)
    r.record("opening", lines.first.map(String.init))
    r.record("attributes", lines.dropFirst().dropLast().map(String.init).sorted())
    r.record("closing", lines.last.map(String.init))
}
