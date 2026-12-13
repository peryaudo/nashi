// SPDX-License-Identifier: Apache-2.0
// Subclass reporting one-unit effective ranges: ranges of enumerateAttribute and longest range.
import Foundation
import ProbeKit

/// A key of the probe's own, made from its raw value.
private func key(_ raw: String) -> NSAttributedString.Key { NSAttributedString.Key(raw) }

/// A range of a location and a length.
private func rg(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

func probe_Foundation_NSAttributedString_n6_subclass_effective_ranges(_ r: Recorder) {
    final class One: NSAttributedString {
        let base: NSAttributedString
        init(base: NSAttributedString) { self.base = base; super.init() }
        required init?(coder: NSCoder) { fatalError() }
        override var string: String { base.string }
        override func attributes(at location: Int, effectiveRange range: NSRangePointer?) -> [NSAttributedString.Key: Any] {
            range?.pointee = NSRange(location: location, length: 1)
            return base.attributes(at: location, effectiveRange: nil)
        }
    }
    let b = NSMutableAttributedString(string: "abcd")
    b.addAttribute(key("k"), value: 1, range: rg(0, 4))
    let s = One(base: b)
    var seen: [[Int]] = []
    s.enumerateAttribute(key("k"), in: rg(0, 4), options: []) { _, range, _ in seen.append([range.location, range.length]) }
    r.record("ranges", seen)
    var lr = NSRange()
    _ = s.attribute(key("k"), at: 0, longestEffectiveRange: &lr, in: rg(0, 4))
    r.record("longest", [lr.location, lr.length])
}
