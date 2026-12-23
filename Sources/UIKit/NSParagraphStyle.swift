// SPDX-License-Identifier: Apache-2.0

// docs/spec/UIKit/ParagraphStyle.md.

import Foundation
internal import NashiRuntime

public enum NSTextAlignment: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case left
    case center
    case right
    case justified
    case natural

    public init?(rawValue: Int) { nashiUnimplemented("NSTextAlignment.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("NSTextAlignment.rawValue") }
}

public enum NSLineBreakMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case byWordWrapping
    case byCharWrapping
    case byClipping
    case byTruncatingHead
    case byTruncatingTail
    case byTruncatingMiddle

    public init?(rawValue: Int) { nashiUnimplemented("NSLineBreakMode.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("NSLineBreakMode.rawValue") }
}

public enum NSWritingDirection: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case natural
    case leftToRight
    case rightToLeft

    public init?(rawValue: Int) { nashiUnimplemented("NSWritingDirection.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("NSWritingDirection.rawValue") }
}

open class NSTextBlock: NSObject {
    public override init() { nashiUnimplemented("NSTextBlock.init()") }
}

open class NSTextList: NSObject {
    public override init() { nashiUnimplemented("NSTextList.init()") }
}

open class NSTextTab: NSObject, NSCopying, NSSecureCoding {
    public struct OptionKey: RawRepresentable, Hashable, Sendable {
        public init(rawValue: String) { nashiUnimplemented("NSTextTab.OptionKey.init(rawValue:)") }
        public var rawValue: String { nashiUnimplemented("NSTextTab.OptionKey.rawValue") }
        public static var columnTerminators: OptionKey { nashiUnimplemented("NSTextTab.OptionKey.columnTerminators") }
    }

    public init(textAlignment alignment: NSTextAlignment, location loc: CGFloat, options: [NSTextTab.OptionKey: Any] = [:]) {
        nashiUnimplemented("NSTextTab.init(textAlignment:location:options:)")
    }

    public required init?(coder: NSCoder) { nashiUnimplemented("NSTextTab.init(coder:)") }

    open var alignment: NSTextAlignment { nashiUnimplemented("NSTextTab.alignment") }
    open var location: CGFloat { nashiUnimplemented("NSTextTab.location") }
    open var options: [NSTextTab.OptionKey: Any] { nashiUnimplemented("NSTextTab.options") }

    open class func columnTerminators(for aLocale: Locale?) -> CharacterSet {
        nashiUnimplemented("NSTextTab.columnTerminators(for:)")
    }

    open func copy(with zone: NSZone? = nil) -> Any { nashiUnimplemented("NSTextTab.copy(with:)") }
    open func encode(with coder: NSCoder) { nashiUnimplemented("NSTextTab.encode(with:)") }
    open class var supportsSecureCoding: Bool { nashiUnimplemented("NSTextTab.supportsSecureCoding") }
}

open class NSParagraphStyle: NSObject, NSCopying, NSMutableCopying, NSSecureCoding {
    public struct LineBreakStrategy: OptionSet, Sendable, BitwiseCopyable {
        public init(rawValue: UInt) { nashiUnimplemented("NSParagraphStyle.LineBreakStrategy.init(rawValue:)") }
        public var rawValue: UInt { nashiUnimplemented("NSParagraphStyle.LineBreakStrategy.rawValue") }

        public static var pushOut: LineBreakStrategy { nashiUnimplemented("NSParagraphStyle.LineBreakStrategy.pushOut") }
        public static var hangulWordPriority: LineBreakStrategy { nashiUnimplemented("NSParagraphStyle.LineBreakStrategy.hangulWordPriority") }
        public static var standard: LineBreakStrategy { nashiUnimplemented("NSParagraphStyle.LineBreakStrategy.standard") }
    }

    public override init() { nashiUnimplemented("NSParagraphStyle.init()") }
    public required init?(coder: NSCoder) { nashiUnimplemented("NSParagraphStyle.init(coder:)") }

    open class var `default`: NSParagraphStyle { nashiUnimplemented("NSParagraphStyle.default") }
    open class func defaultWritingDirection(forLanguage languageName: String?) -> NSWritingDirection {
        nashiUnimplemented("NSParagraphStyle.defaultWritingDirection(forLanguage:)")
    }

    open var alignment: NSTextAlignment { nashiUnimplemented("NSParagraphStyle.alignment") }
    open var firstLineHeadIndent: CGFloat { nashiUnimplemented("NSParagraphStyle.firstLineHeadIndent") }
    open var headIndent: CGFloat { nashiUnimplemented("NSParagraphStyle.headIndent") }
    open var tailIndent: CGFloat { nashiUnimplemented("NSParagraphStyle.tailIndent") }
    open var lineHeightMultiple: CGFloat { nashiUnimplemented("NSParagraphStyle.lineHeightMultiple") }
    open var maximumLineHeight: CGFloat { nashiUnimplemented("NSParagraphStyle.maximumLineHeight") }
    open var minimumLineHeight: CGFloat { nashiUnimplemented("NSParagraphStyle.minimumLineHeight") }
    open var lineSpacing: CGFloat { nashiUnimplemented("NSParagraphStyle.lineSpacing") }
    open var paragraphSpacing: CGFloat { nashiUnimplemented("NSParagraphStyle.paragraphSpacing") }
    open var paragraphSpacingBefore: CGFloat { nashiUnimplemented("NSParagraphStyle.paragraphSpacingBefore") }
    open var tabStops: [NSTextTab] { nashiUnimplemented("NSParagraphStyle.tabStops") }
    open var defaultTabInterval: CGFloat { nashiUnimplemented("NSParagraphStyle.defaultTabInterval") }
    open var textBlocks: [NSTextBlock] { nashiUnimplemented("NSParagraphStyle.textBlocks") }
    open var textLists: [NSTextList] { nashiUnimplemented("NSParagraphStyle.textLists") }
    open var lineBreakMode: NSLineBreakMode { nashiUnimplemented("NSParagraphStyle.lineBreakMode") }
    open var lineBreakStrategy: NSParagraphStyle.LineBreakStrategy { nashiUnimplemented("NSParagraphStyle.lineBreakStrategy") }
    open var hyphenationFactor: Float { nashiUnimplemented("NSParagraphStyle.hyphenationFactor") }
    open var usesDefaultHyphenation: Bool { nashiUnimplemented("NSParagraphStyle.usesDefaultHyphenation") }
    open var allowsDefaultTighteningForTruncation: Bool { nashiUnimplemented("NSParagraphStyle.allowsDefaultTighteningForTruncation") }
    open var baseWritingDirection: NSWritingDirection { nashiUnimplemented("NSParagraphStyle.baseWritingDirection") }

    open func copy(with zone: NSZone? = nil) -> Any { nashiUnimplemented("NSParagraphStyle.copy(with:)") }
    open func mutableCopy(with zone: NSZone? = nil) -> Any { nashiUnimplemented("NSParagraphStyle.mutableCopy(with:)") }
    open func encode(with coder: NSCoder) { nashiUnimplemented("NSParagraphStyle.encode(with:)") }
    open class var supportsSecureCoding: Bool { nashiUnimplemented("NSParagraphStyle.supportsSecureCoding") }
}

open class NSMutableParagraphStyle: NSParagraphStyle, @unchecked Sendable {
    open override var alignment: NSTextAlignment {
        get { nashiUnimplemented("NSMutableParagraphStyle.alignment") }
        set { nashiUnimplemented("NSMutableParagraphStyle.alignment") }
    }
    open override var firstLineHeadIndent: CGFloat {
        get { nashiUnimplemented("NSMutableParagraphStyle.firstLineHeadIndent") }
        set { nashiUnimplemented("NSMutableParagraphStyle.firstLineHeadIndent") }
    }
    open override var headIndent: CGFloat {
        get { nashiUnimplemented("NSMutableParagraphStyle.headIndent") }
        set { nashiUnimplemented("NSMutableParagraphStyle.headIndent") }
    }
    open override var tailIndent: CGFloat {
        get { nashiUnimplemented("NSMutableParagraphStyle.tailIndent") }
        set { nashiUnimplemented("NSMutableParagraphStyle.tailIndent") }
    }
    open override var lineHeightMultiple: CGFloat {
        get { nashiUnimplemented("NSMutableParagraphStyle.lineHeightMultiple") }
        set { nashiUnimplemented("NSMutableParagraphStyle.lineHeightMultiple") }
    }
    open override var maximumLineHeight: CGFloat {
        get { nashiUnimplemented("NSMutableParagraphStyle.maximumLineHeight") }
        set { nashiUnimplemented("NSMutableParagraphStyle.maximumLineHeight") }
    }
    open override var minimumLineHeight: CGFloat {
        get { nashiUnimplemented("NSMutableParagraphStyle.minimumLineHeight") }
        set { nashiUnimplemented("NSMutableParagraphStyle.minimumLineHeight") }
    }
    open override var lineSpacing: CGFloat {
        get { nashiUnimplemented("NSMutableParagraphStyle.lineSpacing") }
        set { nashiUnimplemented("NSMutableParagraphStyle.lineSpacing") }
    }
    open override var paragraphSpacing: CGFloat {
        get { nashiUnimplemented("NSMutableParagraphStyle.paragraphSpacing") }
        set { nashiUnimplemented("NSMutableParagraphStyle.paragraphSpacing") }
    }
    open override var paragraphSpacingBefore: CGFloat {
        get { nashiUnimplemented("NSMutableParagraphStyle.paragraphSpacingBefore") }
        set { nashiUnimplemented("NSMutableParagraphStyle.paragraphSpacingBefore") }
    }
    open override var tabStops: [NSTextTab] {
        get { nashiUnimplemented("NSMutableParagraphStyle.tabStops") }
        set { nashiUnimplemented("NSMutableParagraphStyle.tabStops") }
    }
    open override var defaultTabInterval: CGFloat {
        get { nashiUnimplemented("NSMutableParagraphStyle.defaultTabInterval") }
        set { nashiUnimplemented("NSMutableParagraphStyle.defaultTabInterval") }
    }
    open override var textBlocks: [NSTextBlock] {
        get { nashiUnimplemented("NSMutableParagraphStyle.textBlocks") }
        set { nashiUnimplemented("NSMutableParagraphStyle.textBlocks") }
    }
    open override var textLists: [NSTextList] {
        get { nashiUnimplemented("NSMutableParagraphStyle.textLists") }
        set { nashiUnimplemented("NSMutableParagraphStyle.textLists") }
    }
    open override var lineBreakMode: NSLineBreakMode {
        get { nashiUnimplemented("NSMutableParagraphStyle.lineBreakMode") }
        set { nashiUnimplemented("NSMutableParagraphStyle.lineBreakMode") }
    }
    open override var lineBreakStrategy: NSParagraphStyle.LineBreakStrategy {
        get { nashiUnimplemented("NSMutableParagraphStyle.lineBreakStrategy") }
        set { nashiUnimplemented("NSMutableParagraphStyle.lineBreakStrategy") }
    }
    open override var hyphenationFactor: Float {
        get { nashiUnimplemented("NSMutableParagraphStyle.hyphenationFactor") }
        set { nashiUnimplemented("NSMutableParagraphStyle.hyphenationFactor") }
    }
    open override var usesDefaultHyphenation: Bool {
        get { nashiUnimplemented("NSMutableParagraphStyle.usesDefaultHyphenation") }
        set { nashiUnimplemented("NSMutableParagraphStyle.usesDefaultHyphenation") }
    }
    open override var allowsDefaultTighteningForTruncation: Bool {
        get { nashiUnimplemented("NSMutableParagraphStyle.allowsDefaultTighteningForTruncation") }
        set { nashiUnimplemented("NSMutableParagraphStyle.allowsDefaultTighteningForTruncation") }
    }
    open override var baseWritingDirection: NSWritingDirection {
        get { nashiUnimplemented("NSMutableParagraphStyle.baseWritingDirection") }
        set { nashiUnimplemented("NSMutableParagraphStyle.baseWritingDirection") }
    }

    open func setParagraphStyle(_ obj: NSParagraphStyle) {
        nashiUnimplemented("NSMutableParagraphStyle.setParagraphStyle(_:)")
    }
    open func addTabStop(_ anObject: NSTextTab) { nashiUnimplemented("NSMutableParagraphStyle.addTabStop(_:)") }
    open func removeTabStop(_ anObject: NSTextTab) { nashiUnimplemented("NSMutableParagraphStyle.removeTabStop(_:)") }
}
