// SPDX-License-Identifier: Apache-2.0
// Declarations from docs/spec/UIKit/TextAttributes.md.

@_spi(Nashi) import Foundation
internal import NashiRuntime

// `NSAttributedString.Key.font` is declared in UIFont.swift.
extension NSAttributedString.Key {
    public static let backgroundColor = NSAttributedString.Key("NSBackgroundColor")
    public static let baselineOffset = NSAttributedString.Key("NSBaselineOffset")
    public static let foregroundColor = NSAttributedString.Key("NSColor")
    public static let kern = NSAttributedString.Key("NSKern")
    public static let ligature = NSAttributedString.Key("NSLigature")
    public static let paragraphStyle = NSAttributedString.Key("NSParagraphStyle")
    public static let strikethroughColor = NSAttributedString.Key("NSStrikethroughColor")
    public static let strikethroughStyle = NSAttributedString.Key("NSStrikethrough")
    public static let strokeColor = NSAttributedString.Key("NSStrokeColor")
    public static let strokeWidth = NSAttributedString.Key("NSStrokeWidth")
    public static let tracking = NSAttributedString.Key("CTTracking")
    public static let underlineColor = NSAttributedString.Key("NSUnderlineColor")
    public static let underlineStyle = NSAttributedString.Key("NSUnderline")
    public static let writingDirection = NSAttributedString.Key("NSWritingDirection")
    public static let link = NSAttributedString.Key("NSLink")
    public static let replacementIndex = NSAttributedString.Key("NSReplacementIndex")
    public static let shadow = NSAttributedString.Key("NSShadow")
    public static let textEffect = NSAttributedString.Key("NSTextEffect")
    public static let textHighlightColorScheme = NSAttributedString.Key("NSTextHighlightColorScheme")
    public static let textHighlightStyle = NSAttributedString.Key("NSTextHighlightStyle")
    public static let textItemTag = NSAttributedString.Key("UITextItemTagAttribute")
    public static let adaptiveImageGlyph = NSAttributedString.Key("CTAdaptiveImageProvider")
    public static let attachment = NSAttributedString.Key("NSAttachment")
    public static let accessibilitySpeechAnnouncementPriority = NSAttributedString.Key("UIAccessibilitySpeechAttributeAnnouncementPriority")
    public static let accessibilitySpeechIPANotation = NSAttributedString.Key("UIAccessibilitySpeechAttributeIPANotation")
    public static let accessibilitySpeechLanguage = NSAttributedString.Key("UIAccessibilitySpeechAttributeLanguage")
    public static let accessibilitySpeechPitch = NSAttributedString.Key("UIAccessibilitySpeechAttributePitch")
    public static let accessibilitySpeechPunctuation = NSAttributedString.Key("UIAccessibilitySpeechAttributePunctuation")
    public static let accessibilitySpeechQueueAnnouncement = NSAttributedString.Key("UIAccessibilitySpeechAttributeQueueAnnouncement")
    public static let accessibilitySpeechSpellOut = NSAttributedString.Key("UIAccessibilitySpeechAttributeSpellOut")
    public static let accessibilityTextCustom = NSAttributedString.Key("UIAccessibilityTextAttributeCustom")
    public static let accessibilityTextHeadingLevel = NSAttributedString.Key("UIAccessibilityTextAttributeHeadingLevel")
    public static let UIAccessibilityTextAttributeContext = NSAttributedString.Key("UIAccessibilityTextAttributeContext")
    public static let inlinePresentationIntent = NSAttributedString.Key("NSInlinePresentationIntent")
    public static let presentationIntentAttributeName = NSAttributedString.Key("NSPresentationIntent")
    public static let markdownSourcePosition = NSAttributedString.Key("NSMarkdownSourcePosition")
    public static let alternateDescription = NSAttributedString.Key("NSAlternateDescription")
    public static let imageURL = NSAttributedString.Key("NSImageURL")
    public static let languageIdentifier = NSAttributedString.Key("NSLanguage")
    public static let morphology = NSAttributedString.Key("NSMorphology")
    public static let inflectionRule = NSAttributedString.Key("NSInflect")
    public static let inflectionAlternative = NSAttributedString.Key("NSInflectionAlternative")
    public static let agreeWithArgument = NSAttributedString.Key("NSInflectionAgreementArgument")
    public static let agreeWithConcept = NSAttributedString.Key("NSInflectionAgreementConcept")
    public static let referentConcept = NSAttributedString.Key("NSInflectionReferentConcept")
    public static let localizedNumberFormat = NSAttributedString.Key("NSLocalizedNumberFormat")
    public static let listItemDelimiter = NSAttributedString.Key("NSListItemDelimiter")
    public static let writingToolsExclusionAttributeName = NSAttributedString.Key("WTWritingToolsPreserved")
    public static let expansion = NSAttributedString.Key("NSExpansion")
    public static let obliqueness = NSAttributedString.Key("NSObliqueness")
    public static let verticalGlyphForm = NSAttributedString.Key("CTVerticalForms")
}

@frozen
public struct NSUnderlineStyle: OptionSet, Hashable, Sendable, BitwiseCopyable {
    public init(rawValue: Int) { self.rawValue = rawValue }
    public private(set) var rawValue: Int

    public static let single = NSUnderlineStyle(rawValue: 0x01)
    public static let thick = NSUnderlineStyle(rawValue: 0x02)
    public static let double = NSUnderlineStyle(rawValue: 0x09)
    public static let patternDot = NSUnderlineStyle(rawValue: 0x0100)
    public static let patternDash = NSUnderlineStyle(rawValue: 0x0200)
    public static let patternDashDot = NSUnderlineStyle(rawValue: 0x0300)
    public static let patternDashDotDot = NSUnderlineStyle(rawValue: 0x0400)
    public static let byWord = NSUnderlineStyle(rawValue: 0x8000)
}

// docs/spec/UIKit/TextAttributes.md, U4-U7.
open class NSShadow: NSObject, NSCopying, NSSecureCoding {
    // Nil until a color is set, and again after nil is set. Equality compares it.
    private var color: Any?
    private var isCleared = false
    private static let defaultColor = UIColor(red: 0, green: 0, blue: 0, alpha: 1.0 / 3.0)

    public override init() { super.init() }
    public required init?(coder: NSCoder) { nashiUnimplemented("NSShadow.init(coder:)") }

    open var shadowOffset = CGSize.zero
    open var shadowBlurRadius: CGFloat = 0
    open var shadowColor: Any? {
        get { color ?? (isCleared ? nil : Self.defaultColor) }
        set {
            guard let newValue else {
                color = nil
                isCleared = true
                return
            }
            guard let copyable = newValue as AnyObject as? NSCopying else {
                preconditionFailure("NSShadow.shadowColor: the value does not respond to copyWithZone:")
            }
            color = copyable.copy(with: nil)
            isCleared = false
        }
    }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        let copy = (type(of: self) as NSObject.Type).init() as! NSShadow
        copy.shadowOffset = shadowOffset
        copy.shadowBlurRadius = shadowBlurRadius
        copy.color = color
        copy.isCleared = isCleared
        return copy
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSShadow else { return false }
        if other === self { return true }
        guard shadowOffset == other.shadowOffset, shadowBlurRadius == other.shadowBlurRadius else { return false }
        guard let color, let theirs = other.color else { return color == nil && other.color == nil }
        return (color as AnyObject).isEqual(theirs)
    }

    open override var hash: Int {
        var hasher = Hasher()
        hasher.combine(shadowOffset.width)
        hasher.combine(shadowOffset.height)
        hasher.combine(shadowBlurRadius)
        return hasher.finalize()
    }

    open func encode(with coder: NSCoder) { nashiUnimplemented("NSShadow.encode(with:)") }
    open class var supportsSecureCoding: Bool { true }
}

// docs/spec/UIKit/TextAttributes.md, U9-U16.
open class NSTextAttachment: NSObject, NSSecureCoding {
    private var storedContents: Data?
    private var storedType: String?
    private var storedImage: UIImage?
    // Given by a caller, or made when first read.
    private var storedWrapper: FileWrapper?

    public override init() { super.init() }

    public init(data contentData: Data?, ofType uti: String?) {
        storedContents = contentData
        storedType = uti
        super.init()
    }

    public convenience init(image: UIImage) {
        self.init(data: nil, ofType: nil)
        self.image = image
    }

    public required init?(coder: NSCoder) { nashiUnimplemented("NSTextAttachment.init(coder:)") }

    open class var character: Int { 0xFFFC }

    open var bounds = CGRect.zero

    open var contents: Data? {
        get { storedContents }
        set {
            storedContents = newValue
            storedImage = nil
            storedWrapper = nil
        }
    }

    open var fileType: String? {
        get { storedType }
        set {
            storedType = newValue
            storedImage = nil
            storedWrapper = nil
        }
    }

    // Contents are never decoded into it.
    open var image: UIImage? {
        get { storedImage }
        set {
            storedImage = newValue
            storedContents = nil
            storedType = nil
            storedWrapper = nil
        }
    }

    open var fileWrapper: FileWrapper? {
        get {
            if storedWrapper == nil, storedImage != nil || (storedContents != nil && storedType != nil) {
                storedWrapper = FileWrapper(nashiAttachment: ())
            }
            return storedWrapper
        }
        set {
            // A wrapper's type and name cannot be read until Foundation declares FileWrapper.
            guard newValue == nil else { nashiUnimplemented("NSTextAttachment.fileWrapper") }
            storedImage = nil
            storedContents = nil
            storedType = nil
            storedWrapper = nil
        }
    }

    open var allowsTextAttachmentView = true
    open var usesTextAttachmentView: Bool { allowsTextAttachmentView }
    open var lineLayoutPadding: CGFloat = 0

    private static let providerLock = NSLock()
    nonisolated(unsafe) private static var providers: [String: AnyClass] = [:]

    open class func registerViewProviderClass(_ textAttachmentViewProviderClass: AnyClass, forFileType fileType: String) {
        providerLock.lock()
        defer { providerLock.unlock() }
        providers[fileType] = textAttachmentViewProviderClass
    }

    open class func textAttachmentViewProviderClass(forFileType fileType: String) -> AnyClass? {
        providerLock.lock()
        defer { providerLock.unlock() }
        return providers[fileType]
    }

    open func encode(with coder: NSCoder) { nashiUnimplemented("NSTextAttachment.encode(with:)") }
    open class var supportsSecureCoding: Bool { true }
}

extension NSAttributedString {
    public convenience init(attachment: NSTextAttachment) {
        self.init(attachment: attachment, attributes: [:])
    }

    public convenience init(attachment: NSTextAttachment, attributes: [NSAttributedString.Key: Any] = [:]) {
        var all = attributes
        all[.attachment] = attachment
        let character = String(UnicodeScalar(UInt16(NSTextAttachment.character))!)
        self.init(string: character, attributes: all)
    }
}
