// SPDX-License-Identifier: Apache-2.0
// docs/spec/Foundation/NSAttributedString.md [MS], [MSm], [G-M], M1-M11, U27-U37.

import ObjectiveC

@objc(NSMutableAttributedString)
open class NSMutableAttributedString: NSAttributedString {
    @objc(copyWithZone:)
    open override func copy(with zone: NSZone? = nil) -> Any {
        NSAttributedString(attributedString: self)
    }

    open func replaceCharacters(in range: NSRange, with str: String) {
        let span = checked(range)
        let replacement = AttributeRuns(length: str.utf16.count, values: runs.inherited(at: span))
        let updated = runs.replacing(span, with: replacement)
        units.replaceSubrange(span, with: str.utf16)
        runs = updated
    }

    open func setAttributes(_ attrs: [Key: Any]?, range: NSRange) {
        let span = checked(range)
        if span.isEmpty { return }
        runs = runs.replacing(span, with: AttributeRuns(length: span.count, values: Attributes(keys: attrs ?? [:])))
    }

    open func addAttribute(_ name: Key, value: Any, range: NSRange) {
        if range.length == 0 { return }
        addAttributes([name: value], range: range)
    }

    open func addAttributes(_ attrs: [Key: Any] = [:], range: NSRange) {
        let span = checked(range)
        if span.isEmpty || attrs.isEmpty { return }
        let new = Attributes(keys: attrs)
        let merged = runs.slice(span) { $0.merging(new) { _, value in value } }
        runs = runs.replacing(span, with: merged)
    }

    open func removeAttribute(_ name: Key, range: NSRange) {
        let span = checked(range)
        if span.isEmpty { return }
        let key = name.rawValue as NSString
        let removed = runs.slice(span) { values in
            var kept = values
            kept.removeValue(forKey: key)
            return kept
        }
        runs = runs.replacing(span, with: removed)
    }

    open func deleteCharacters(in range: NSRange) {
        replaceCharacters(in: range, with: "")
    }

    open func replaceCharacters(in range: NSRange, with attrString: NSAttributedString) {
        // U29. The source may be the receiver. Read its runs after the text edit.
        let count = attrString.length
        replaceCharacters(in: range, with: attrString.string)
        var offset = 0
        while offset < count {
            var part = NSMakeRange(0, 0)
            let values = attrString.attributes(at: offset, effectiveRange: &part)
            let start = range.location + offset
            let amount = min(NSMaxRange(part) - offset, length - start)
            setAttributes(values, range: NSMakeRange(start, amount))
            offset += amount
        }
    }

    open func insert(_ attrString: NSAttributedString, at loc: Int) {
        replaceCharacters(in: NSMakeRange(loc, 0), with: attrString)
    }

    open func append(_ attrString: NSAttributedString) {
        insert(attrString, at: length)
    }

    open func setAttributedString(_ attrString: NSAttributedString) {
        replaceCharacters(in: NSMakeRange(0, length), with: attrString)
    }

    // docs/spec/Foundation/NSAttributedString.md M10. Only subclasses group edits.
    open func beginEditing() {}
    // docs/spec/Foundation/NSAttributedString.md M10, U36. Changes are immediate.
    open func endEditing() {}

    open var mutableString: NSMutableString { MutableText(self) }
}

// Each read supplies a distinct live view. All changes go through M2.
private final class MutableText: NSMutableString {
    private var owner: NSMutableAttributedString!

    convenience init(_ owner: NSMutableAttributedString) {
        self.init()
        self.owner = owner
    }

    override var length: Int { owner.length }
    override func character(at index: Int) -> unichar { owner.units[index] }

    override func getCharacters(_ buffer: UnsafeMutablePointer<unichar>, range: NSRange) {
        for (index, unit) in owner.units[owner.checked(range)].enumerated() {
            buffer[index] = unit
        }
    }

    override func copy(with zone: NSZone? = nil) -> Any { owner.string as NSString }

    override func replaceCharacters(in range: NSRange, with aString: String) {
        owner.replaceCharacters(in: range, with: aString)
    }

    override func append(_ aString: String) {
        replaceCharacters(in: NSMakeRange(length, 0), with: aString)
    }

    override func insert(_ aString: String, at loc: Int) {
        replaceCharacters(in: NSMakeRange(loc, 0), with: aString)
    }

    override func deleteCharacters(in range: NSRange) {
        owner.deleteCharacters(in: range)
    }

    override func setString(_ aString: String) {
        replaceCharacters(in: NSMakeRange(0, length), with: aString)
    }
}
