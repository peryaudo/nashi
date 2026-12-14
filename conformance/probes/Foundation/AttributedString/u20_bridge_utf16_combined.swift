// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u20_bridge_utf16_combined(_ r: Recorder) {
    let url = URL(string: "https://example.test/image")!
    let attributes = AttributeContainer.link(url).imageURL(url).languageIdentifier("en")
        .replacementIndex(2).alternateDescription("image")
    var value = AttributedString("e\u{301}", attributes: attributes)
    value.append(AttributedString("b"))
    let object = NSAttributedString(value)
    r.record("length", object.length)
    var range = NSRange(location: 0, length: 0)
    let dictionary = object.attributes(at: 0, effectiveRange: &range)
    r.record("range", [range.location, range.length])
    r.record("keys", dictionary.keys.map { $0.rawValue }.sorted())
    r.record("urlKeys", dictionary.filter { $0.value is NSURL }.keys.map { $0.rawValue }.sorted())
    r.record("textKeys", dictionary.filter { $0.value is NSString }.keys.map { $0.rawValue }.sorted())
    r.record("numberKeys", dictionary.filter { $0.value is NSNumber }.keys.map { $0.rawValue }.sorted())
    r.record(
        "nativeURLKeys",
        dictionary.filter { type(of: $0.value) == URL.self }.keys.map { $0.rawValue }.sorted())
    r.record(
        "nativeStringKeys",
        dictionary.filter { type(of: $0.value) == String.self }.keys.map { $0.rawValue }.sorted())
    r.record(
        "nativeIntegerKeys",
        dictionary.filter { type(of: $0.value) == Int.self }.keys.map { $0.rawValue }.sorted())
}
