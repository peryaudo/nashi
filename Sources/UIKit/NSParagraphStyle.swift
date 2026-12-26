// SPDX-License-Identifier: Apache-2.0

// docs/spec/UIKit/ParagraphStyle.md.

import Foundation
internal import NashiRuntime

@frozen
public struct NSTextAlignment: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public static let left = Self(rawValue: 0)!
    public static let center = Self(rawValue: 1)!
    public static let right = Self(rawValue: 2)!
    public static let justified = Self(rawValue: 3)!
    public static let natural = Self(rawValue: 4)!

    public init?(rawValue: Int) { self.rawValue = rawValue }
    public let rawValue: Int
}

@frozen
public struct NSLineBreakMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public static let byWordWrapping = Self(rawValue: 0)!
    public static let byCharWrapping = Self(rawValue: 1)!
    public static let byClipping = Self(rawValue: 2)!
    public static let byTruncatingHead = Self(rawValue: 3)!
    public static let byTruncatingTail = Self(rawValue: 4)!
    public static let byTruncatingMiddle = Self(rawValue: 5)!

    public init?(rawValue: Int) { self.rawValue = rawValue }
    public let rawValue: Int
}

@frozen
public struct NSWritingDirection: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public static let natural = Self(rawValue: -1)!
    public static let leftToRight = Self(rawValue: 0)!
    public static let rightToLeft = Self(rawValue: 1)!

    public init?(rawValue: Int) { self.rawValue = rawValue }
    public let rawValue: Int
}

open class NSTextList: NSObject {
    public override init() { nashiUnimplemented("NSTextList.init()") }
}

open class NSTextTab: NSObject, NSCopying, NSSecureCoding {
    public struct OptionKey: RawRepresentable, Hashable, Sendable {
        public init(rawValue: String) { self.rawValue = rawValue }
        public let rawValue: String
        public static let columnTerminators = OptionKey(rawValue: "NSTabColumnTerminatorsAttributeName")
    }

    public init(textAlignment alignment: NSTextAlignment, location loc: CGFloat, options: [NSTextTab.OptionKey: Any] = [:]) {
        self.alignment = alignment
        location = loc
        self.options = options
        super.init()
    }

    public required init?(coder: NSCoder) { nashiUnimplemented("NSTextTab.init(coder:)") }

    open private(set) var alignment: NSTextAlignment
    open private(set) var location: CGFloat
    open private(set) var options: [NSTextTab.OptionKey: Any]

    open class func columnTerminators(for aLocale: Locale?) -> CharacterSet {
        guard let separator = (aLocale ?? .current).decimalSeparator else {
            nashiUnimplemented("NSTextTab.columnTerminators(for:)")
        }
        return CharacterSet(charactersIn: separator)
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSTextTab else { return false }
        if other === self { return true }
        return alignment == other.alignment && location == other.location && options.count == other.options.count
            && options.allSatisfy { key, value in other.options[key].map { Self.sameValue(value, $0) } ?? false }
    }

    open override var hash: Int {
        var hasher = Hasher()
        hasher.combine(alignment)
        hasher.combine(location)
        hasher.combine(options.count)
        return hasher.finalize()
    }

    private static func sameValue(_ a: Any, _ b: Any) -> Bool {
        if let a = a as? AnyHashable, let b = b as? AnyHashable { return a == b }
        return a as AnyObject === b as AnyObject
    }

    open func copy(with zone: NSZone? = nil) -> Any { self }
    open func encode(with coder: NSCoder) { nashiUnimplemented("NSTextTab.encode(with:)") }
    // docs/spec/UIKit/ParagraphStyle.md, U20.
    open class var supportsSecureCoding: Bool { true }
}

open class NSParagraphStyle: NSObject, NSCopying, NSMutableCopying, NSSecureCoding {
    @frozen
    public struct LineBreakStrategy: OptionSet, Sendable, BitwiseCopyable {
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public private(set) var rawValue: UInt

        public static let pushOut = LineBreakStrategy(rawValue: 1)
        public static let hangulWordPriority = LineBreakStrategy(rawValue: 2)
        public static let standard = LineBreakStrategy(rawValue: 0xFFFF)
    }

    fileprivate struct Values {
        nonisolated(unsafe) static let defaultTabStops = (1...12).map {
            NSTextTab(textAlignment: .left, location: CGFloat($0) * 28)
        }

        var alignment = NSTextAlignment.natural
        var firstLineHeadIndent: CGFloat = 0
        var headIndent: CGFloat = 0
        var tailIndent: CGFloat = 0
        var lineHeightMultiple: CGFloat = 0
        var maximumLineHeight: CGFloat = 0
        var minimumLineHeight: CGFloat = 0
        var lineSpacing: CGFloat = 0
        var paragraphSpacing: CGFloat = 0
        var paragraphSpacingBefore: CGFloat = 0
        var tabStops = defaultTabStops
        var defaultTabInterval: CGFloat = 0
        var textLists: [NSTextList] = []
        var lineBreakMode = NSLineBreakMode.byWordWrapping
        var lineBreakStrategy: LineBreakStrategy = []
        var hyphenationFactor: Float = 0
        var usesDefaultHyphenation = false
        var allowsDefaultTighteningForTruncation = false
        var baseWritingDirection = NSWritingDirection.natural
        /// Set by `setParagraphStyle(_:)`. No getter shows it, but equality does.
        var isReplaced = false

        func equals(_ other: Values) -> Bool {
            alignment == other.alignment && firstLineHeadIndent == other.firstLineHeadIndent
                && headIndent == other.headIndent && tailIndent == other.tailIndent
                && lineHeightMultiple == other.lineHeightMultiple && maximumLineHeight == other.maximumLineHeight
                && minimumLineHeight == other.minimumLineHeight && lineSpacing == other.lineSpacing
                && paragraphSpacing == other.paragraphSpacing && paragraphSpacingBefore == other.paragraphSpacingBefore
                && tabStops == other.tabStops && defaultTabInterval == other.defaultTabInterval
                && textLists == other.textLists && lineBreakMode == other.lineBreakMode
                && lineBreakStrategy == other.lineBreakStrategy && hyphenationFactor == other.hyphenationFactor
                && usesDefaultHyphenation == other.usesDefaultHyphenation
                && allowsDefaultTighteningForTruncation == other.allowsDefaultTighteningForTruncation
                && baseWritingDirection == other.baseWritingDirection && isReplaced == other.isReplaced
        }
    }

    fileprivate var values = Values()

    public override init() {
        _ = servesCoreText
        super.init()
    }
    public required init?(coder: NSCoder) { nashiUnimplemented("NSParagraphStyle.init(coder:)") }

    private nonisolated(unsafe) static let shared = NSParagraphStyle()
    open class var `default`: NSParagraphStyle { shared }

    open class func defaultWritingDirection(forLanguage languageName: String?) -> NSWritingDirection {
        let language = languageName.map { Locale.Language(identifier: $0) } ?? Locale.current.language
        return language.characterDirection == .rightToLeft ? .rightToLeft : .leftToRight
    }

    open var alignment: NSTextAlignment { values.alignment }
    open var firstLineHeadIndent: CGFloat { values.firstLineHeadIndent }
    open var headIndent: CGFloat { values.headIndent }
    open var tailIndent: CGFloat { values.tailIndent }
    open var lineHeightMultiple: CGFloat { values.lineHeightMultiple }
    open var maximumLineHeight: CGFloat { values.maximumLineHeight }
    open var minimumLineHeight: CGFloat { values.minimumLineHeight }
    open var lineSpacing: CGFloat { values.lineSpacing }
    open var paragraphSpacing: CGFloat { values.paragraphSpacing }
    open var paragraphSpacingBefore: CGFloat { values.paragraphSpacingBefore }
    open var tabStops: [NSTextTab] { values.tabStops }
    open var defaultTabInterval: CGFloat { values.defaultTabInterval }
    open var textLists: [NSTextList] { values.textLists }
    open var lineBreakMode: NSLineBreakMode { values.lineBreakMode }
    open var lineBreakStrategy: NSParagraphStyle.LineBreakStrategy { values.lineBreakStrategy }
    open var hyphenationFactor: Float {
        values.usesDefaultHyphenation && values.hyphenationFactor == 0 ? 0.9 : values.hyphenationFactor
    }
    open var usesDefaultHyphenation: Bool { values.usesDefaultHyphenation }
    open var allowsDefaultTighteningForTruncation: Bool { values.allowsDefaultTighteningForTruncation }
    open var baseWritingDirection: NSWritingDirection { values.baseWritingDirection }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSParagraphStyle else { return false }
        return other === self || values.equals(other.values)
    }

    open override var hash: Int {
        var hasher = Hasher()
        hasher.combine(values.alignment)
        hasher.combine(values.firstLineHeadIndent)
        hasher.combine(values.headIndent)
        hasher.combine(values.tabStops.count)
        return hasher.finalize()
    }

    open func copy(with zone: NSZone? = nil) -> Any { self }

    open func mutableCopy(with zone: NSZone? = nil) -> Any {
        let copy = NSMutableParagraphStyle()
        copy.values = values
        return copy
    }

    open func encode(with coder: NSCoder) { nashiUnimplemented("NSParagraphStyle.encode(with:)") }
    // docs/spec/UIKit/ParagraphStyle.md, U20.
    open class var supportsSecureCoding: Bool { true }
}

open class NSMutableParagraphStyle: NSParagraphStyle {
    open override var alignment: NSTextAlignment {
        get { super.alignment }
        set { values.alignment = newValue }
    }
    open override var firstLineHeadIndent: CGFloat {
        get { super.firstLineHeadIndent }
        set { values.firstLineHeadIndent = newValue }
    }
    open override var headIndent: CGFloat {
        get { super.headIndent }
        set { values.headIndent = newValue }
    }
    open override var tailIndent: CGFloat {
        get { super.tailIndent }
        set { values.tailIndent = newValue }
    }
    open override var lineHeightMultiple: CGFloat {
        get { super.lineHeightMultiple }
        set { values.lineHeightMultiple = newValue }
    }
    open override var maximumLineHeight: CGFloat {
        get { super.maximumLineHeight }
        set { values.maximumLineHeight = newValue }
    }
    open override var minimumLineHeight: CGFloat {
        get { super.minimumLineHeight }
        set { values.minimumLineHeight = newValue }
    }
    open override var lineSpacing: CGFloat {
        get { super.lineSpacing }
        set { values.lineSpacing = newValue }
    }
    open override var paragraphSpacing: CGFloat {
        get { super.paragraphSpacing }
        set { values.paragraphSpacing = newValue }
    }
    open override var paragraphSpacingBefore: CGFloat {
        get { super.paragraphSpacingBefore }
        set { values.paragraphSpacingBefore = newValue }
    }
    // A second property rather than an override, which cannot add the optionality that assigning nil needs.
    @_nonoverride open var tabStops: [NSTextTab]! {
        get { values.tabStops }
        set { values.tabStops = newValue ?? Values.defaultTabStops }
    }
    open override var defaultTabInterval: CGFloat {
        get { super.defaultTabInterval }
        set { values.defaultTabInterval = newValue }
    }
    open override var textLists: [NSTextList] {
        get { super.textLists }
        set { values.textLists = newValue }
    }
    open override var lineBreakMode: NSLineBreakMode {
        get { super.lineBreakMode }
        set { values.lineBreakMode = newValue }
    }
    open override var lineBreakStrategy: NSParagraphStyle.LineBreakStrategy {
        get { super.lineBreakStrategy }
        set { values.lineBreakStrategy = newValue }
    }
    open override var hyphenationFactor: Float {
        get { super.hyphenationFactor }
        set { values.hyphenationFactor = newValue }
    }
    open override var usesDefaultHyphenation: Bool {
        get { super.usesDefaultHyphenation }
        set { values.usesDefaultHyphenation = newValue }
    }
    open override var allowsDefaultTighteningForTruncation: Bool {
        get { super.allowsDefaultTighteningForTruncation }
        set { values.allowsDefaultTighteningForTruncation = newValue }
    }
    open override var baseWritingDirection: NSWritingDirection {
        get { super.baseWritingDirection }
        set { values.baseWritingDirection = newValue }
    }

    open override func copy(with zone: NSZone? = nil) -> Any {
        let copy = NSParagraphStyle()
        copy.values = values
        return copy
    }

    open func setParagraphStyle(_ obj: NSParagraphStyle) {
        // Cleared before the source is read: a style that replaces itself loses this flag alone.
        values.allowsDefaultTighteningForTruncation = false
        values = obj.values
        values.isReplaced = true
    }

    /// Inserts after the last stop no farther from the margin, looking from the end: the array may be unsorted.
    open func addTabStop(_ anObject: NSTextTab) {
        let index = values.tabStops.lastIndex { $0.location <= anObject.location }.map { $0 + 1 } ?? 0
        values.tabStops.insert(anObject, at: index)
    }

    open func removeTabStop(_ anObject: NSTextTab) {
        if let index = values.tabStops.firstIndex(of: anObject) {
            values.tabStops.remove(at: index)
        }
    }
}
