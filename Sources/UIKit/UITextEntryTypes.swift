// SPDX-License-Identifier: Apache-2.0
// The public types of text entry, declared after docs/spec/UIKit/KeyboardNotifications.md and unimplemented.
// Their behavior belongs to UIKit/TextInput. What is left out is in docs/known-gaps/UIKit/KeyboardNotifications.md.
import Foundation
import CoreGraphics
import QuartzCore
internal import NashiRuntime

@objc
@frozen public enum UIKeyboardType: Int, Sendable, BitwiseCopyable {
    case `default`, asciiCapable, numbersAndPunctuation, URL, numberPad, phonePad, namePhonePad, emailAddress, decimalPad, twitter, webSearch, asciiCapableNumberPad

    public static var alphabet: UIKeyboardType { nashiUnimplemented("UIKeyboardType.alphabet") }
    public init?(rawValue: Int) { nashiUnimplemented("UIKeyboardType.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIKeyboardType.rawValue") }
}

@objc
@frozen public enum UIKeyboardAppearance: Int, Sendable, BitwiseCopyable {
    case `default`, dark, light

    public static var alert: UIKeyboardAppearance { nashiUnimplemented("UIKeyboardAppearance.alert") }
    public init?(rawValue: Int) { nashiUnimplemented("UIKeyboardAppearance.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIKeyboardAppearance.rawValue") }
}

@objc
@frozen public enum UIReturnKeyType: Int, Sendable, BitwiseCopyable {
    case `default`, go, google, join, next, route, search, send, yahoo, done, emergencyCall, `continue`

    public init?(rawValue: Int) { nashiUnimplemented("UIReturnKeyType.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIReturnKeyType.rawValue") }
}

@objc
@frozen public enum UITextAutocapitalizationType: Int, Sendable, BitwiseCopyable {
    case none, words, sentences, allCharacters

    public init?(rawValue: Int) { nashiUnimplemented("UITextAutocapitalizationType.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UITextAutocapitalizationType.rawValue") }
}

@objc
@frozen public enum UITextAutocorrectionType: Int, Sendable, BitwiseCopyable {
    case `default`, no, yes

    public init?(rawValue: Int) { nashiUnimplemented("UITextAutocorrectionType.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UITextAutocorrectionType.rawValue") }
}

@objc
@frozen public enum UITextSpellCheckingType: Int, Sendable, BitwiseCopyable {
    case `default`, no, yes

    public init?(rawValue: Int) { nashiUnimplemented("UITextSpellCheckingType.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UITextSpellCheckingType.rawValue") }
}

@objc
@frozen public enum UITextInlinePredictionType: Int, Sendable, BitwiseCopyable {
    case `default`, no, yes

    public init?(rawValue: Int) { nashiUnimplemented("UITextInlinePredictionType.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UITextInlinePredictionType.rawValue") }
}

@objc
@frozen public enum UITextSmartQuotesType: Int, Sendable, BitwiseCopyable {
    case `default`, no, yes

    public init?(rawValue: Int) { nashiUnimplemented("UITextSmartQuotesType.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UITextSmartQuotesType.rawValue") }
}

@objc
@frozen public enum UITextSmartDashesType: Int, Sendable, BitwiseCopyable {
    case `default`, no, yes

    public init?(rawValue: Int) { nashiUnimplemented("UITextSmartDashesType.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UITextSmartDashesType.rawValue") }
}

@objc
@frozen public enum UITextSmartInsertDeleteType: Int, Sendable, BitwiseCopyable {
    case `default`, no, yes

    public init?(rawValue: Int) { nashiUnimplemented("UITextSmartInsertDeleteType.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UITextSmartInsertDeleteType.rawValue") }
}

@objc
@frozen public enum UIWritingToolsBehavior: Int, Sendable, BitwiseCopyable {
    case none, `default`, complete, limited

    public init?(rawValue: Int) { nashiUnimplemented("UIWritingToolsBehavior.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIWritingToolsBehavior.rawValue") }
}

@objc
@frozen public enum UITextMathExpressionCompletionType: Int, Sendable, BitwiseCopyable {
    case `default`, no, yes

    public init?(rawValue: Int) { nashiUnimplemented("UITextMathExpressionCompletionType.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UITextMathExpressionCompletionType.rawValue") }
}

@MainActor
@objc(UITextInputTraits)
public protocol UITextInputTraits: NSObjectProtocol {
    @objc optional var keyboardType: UIKeyboardType { get set }
    @objc optional var keyboardAppearance: UIKeyboardAppearance { get set }
    @objc optional var returnKeyType: UIReturnKeyType { get set }
    @objc(secureTextEntry) optional var isSecureTextEntry: Bool { @objc(isSecureTextEntry) get set }
    @objc optional var enablesReturnKeyAutomatically: Bool { get set }
    @objc optional var allowsNumberPadPopover: Bool { get set }
    @objc optional var autocapitalizationType: UITextAutocapitalizationType { get set }
    @objc optional var autocorrectionType: UITextAutocorrectionType { get set }
    @objc optional var spellCheckingType: UITextSpellCheckingType { get set }
    @objc optional var inlinePredictionType: UITextInlinePredictionType { get set }
    @objc optional var smartQuotesType: UITextSmartQuotesType { get set }
    @objc optional var smartDashesType: UITextSmartDashesType { get set }
    @objc optional var smartInsertDeleteType: UITextSmartInsertDeleteType { get set }
    @objc optional var writingToolsBehavior: UIWritingToolsBehavior { get set }
    @objc optional var mathExpressionCompletionType: UITextMathExpressionCompletionType { get set }
}

@MainActor
@objc(UIKeyInput)
public protocol UIKeyInput: UITextInputTraits {
    var hasText: Bool { get }

    @objc(insertText:)
    func insertText(_ text: String)

    func deleteBackward()
}

@MainActor
@objc(UITextField)
open class UITextField: UIControl, UIKeyInput {
    @objc(UITextFieldDidEndEditingReason)
    @frozen public enum DidEndEditingReason: Int, Sendable, BitwiseCopyable {
        case committed

        public init?(rawValue: Int) { nashiUnimplemented("UITextField.DidEndEditingReason.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UITextField.DidEndEditingReason.rawValue") }
    }

    // An imported C enumeration: any raw value makes one.
    @frozen public struct BorderStyle: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public static let none = Self(rawValue: 0)!
        public static let line = Self(rawValue: 1)!
        public static let bezel = Self(rawValue: 2)!
        public static let roundedRect = Self(rawValue: 3)!

        public init?(rawValue: Int) { self.rawValue = rawValue }
        public let rawValue: Int
    }

    // The inventory probes establish the declarations of these editing APIs.
    @objc(UITextFieldViewMode)
    @frozen public enum ViewMode: Int, Sendable, BitwiseCopyable {
        case never, whileEditing, unlessEditing, always

        public init?(rawValue: Int) { nashiUnimplemented("UITextField.ViewMode.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UITextField.ViewMode.rawValue") }
    }

    public struct TextDidBeginEditingMessage {}
    public struct TextDidChangeMessage {}
    public struct TextDidEndEditingMessage {}

    open var attributedText: NSAttributedString? {
        get { nashiUnimplemented("UITextField.attributedText") }
        set { nashiUnimplemented("UITextField.attributedText") }
    }
    open var attributedPlaceholder: NSAttributedString? {
        get { nashiUnimplemented("UITextField.attributedPlaceholder") }
        set { nashiUnimplemented("UITextField.attributedPlaceholder") }
    }
    open var defaultTextAttributes: [NSAttributedString.Key: Any] {
        get { nashiUnimplemented("UITextField.defaultTextAttributes") }
        set { nashiUnimplemented("UITextField.defaultTextAttributes") }
    }
    open var typingAttributes: [NSAttributedString.Key: Any]? {
        get { nashiUnimplemented("UITextField.typingAttributes") }
        set { nashiUnimplemented("UITextField.typingAttributes") }
    }
    open var adjustsFontSizeToFitWidth: Bool {
        get { nashiUnimplemented("UITextField.adjustsFontSizeToFitWidth") }
        set { nashiUnimplemented("UITextField.adjustsFontSizeToFitWidth") }
    }
    open var minimumFontSize: CGFloat {
        get { nashiUnimplemented("UITextField.minimumFontSize") }
        set { nashiUnimplemented("UITextField.minimumFontSize") }
    }
    open var clearsOnBeginEditing: Bool {
        get { nashiUnimplemented("UITextField.clearsOnBeginEditing") }
        set { nashiUnimplemented("UITextField.clearsOnBeginEditing") }
    }
    open var clearsOnInsertion: Bool {
        get { nashiUnimplemented("UITextField.clearsOnInsertion") }
        set { nashiUnimplemented("UITextField.clearsOnInsertion") }
    }
    open var allowsEditingTextAttributes: Bool {
        get { nashiUnimplemented("UITextField.allowsEditingTextAttributes") }
        set { nashiUnimplemented("UITextField.allowsEditingTextAttributes") }
    }
    open var background: UIImage? {
        get { nashiUnimplemented("UITextField.background") }
        set { nashiUnimplemented("UITextField.background") }
    }
    open var disabledBackground: UIImage? {
        get { nashiUnimplemented("UITextField.disabledBackground") }
        set { nashiUnimplemented("UITextField.disabledBackground") }
    }
    open var clearButtonMode: ViewMode {
        get { nashiUnimplemented("UITextField.clearButtonMode") }
        set { nashiUnimplemented("UITextField.clearButtonMode") }
    }
    open var leftView: UIView? {
        get { nashiUnimplemented("UITextField.leftView") }
        set { nashiUnimplemented("UITextField.leftView") }
    }
    open var leftViewMode: ViewMode {
        get { nashiUnimplemented("UITextField.leftViewMode") }
        set { nashiUnimplemented("UITextField.leftViewMode") }
    }
    open var rightView: UIView? {
        get { nashiUnimplemented("UITextField.rightView") }
        set { nashiUnimplemented("UITextField.rightView") }
    }
    open var rightViewMode: ViewMode {
        get { nashiUnimplemented("UITextField.rightViewMode") }
        set { nashiUnimplemented("UITextField.rightViewMode") }
    }
    open var inputView: UIView? {
        get { nashiUnimplemented("UITextField.inputView") }
        set { nashiUnimplemented("UITextField.inputView") }
    }
    open var inputAccessoryView: UIView? {
        get { nashiUnimplemented("UITextField.inputAccessoryView") }
        set { nashiUnimplemented("UITextField.inputAccessoryView") }
    }
    open var interactionState: Any {
        get { nashiUnimplemented("UITextField.interactionState") }
        set { nashiUnimplemented("UITextField.interactionState") }
    }
    open var isEditing: Bool { nashiUnimplemented("UITextField.isEditing") }

    public nonisolated class var didEndEditingReasonUserInfoKey: String {
        nashiUnimplemented("UITextField.didEndEditingReasonUserInfoKey")
    }
    public nonisolated class var textDidBeginEditingNotification: NSNotification.Name {
        nashiUnimplemented("UITextField.textDidBeginEditingNotification")
    }
    public nonisolated class var textDidChangeNotification: NSNotification.Name {
        nashiUnimplemented("UITextField.textDidChangeNotification")
    }
    public nonisolated class var textDidEndEditingNotification: NSNotification.Name {
        nashiUnimplemented("UITextField.textDidEndEditingNotification")
    }

    open func drawText(in rect: CGRect) { nashiUnimplemented("UITextField.drawText(in:)") }
    open func drawPlaceholder(in rect: CGRect) { nashiUnimplemented("UITextField.drawPlaceholder(in:)") }
    open func borderRect(forBounds bounds: CGRect) -> CGRect {
        nashiUnimplemented("UITextField.borderRect(forBounds:)")
    }
    open func editingRect(forBounds bounds: CGRect) -> CGRect {
        borderedArea(of: bounds, member: "UITextField.editingRect(forBounds:)")
    }
    open func clearButtonRect(forBounds bounds: CGRect) -> CGRect {
        nashiUnimplemented("UITextField.clearButtonRect(forBounds:)")
    }
    open func leftViewRect(forBounds bounds: CGRect) -> CGRect {
        nashiUnimplemented("UITextField.leftViewRect(forBounds:)")
    }
    open func rightViewRect(forBounds bounds: CGRect) -> CGRect {
        nashiUnimplemented("UITextField.rightViewRect(forBounds:)")
    }

    open var placeholder: String? { didSet { setNeedsLayout() } }
    private var storedFont: UIFont?
    open var font: UIFont? {
        get { storedFont ?? UIFont.systemFont(ofSize: 17) }
        set { storedFont = newValue; setNeedsLayout() }
    }
    // The documentation says that the assignment of nil raises.
    private var storedTextColor = UIColor.label
    open var textColor: UIColor? {
        get { storedTextColor }
        set {
            guard let newValue else { nashiUnimplemented("UITextField.textColor") }
            storedTextColor = newValue
            setNeedsLayout()
        }
    }
    open var textAlignment = NSTextAlignment.natural { didSet { setNeedsLayout() } }
    open var borderStyle = BorderStyle.none { didSet { setNeedsLayout() } }
    open var isSecureTextEntry = false { didSet { setNeedsLayout() } }
    // docs/spec/UIKit/TextInput.md, "Drawing".
    open func textRect(forBounds bounds: CGRect) -> CGRect {
        borderedArea(of: bounds, member: "UITextField.textRect(forBounds:)")
    }
    open func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        let area = textRect(forBounds: bounds)
        let scale = window?.screen.scale ?? UIScreen.main.scale
        var height: CGFloat = 0
        if let placeholder, !placeholder.isEmpty, let font {
            height = min((font.lineHeight * scale).rounded(.up) / scale, bounds.height)
        }
        let offset = ((area.height - height) * scale / 2).rounded() / scale
        return CGRect(x: area.minX, y: area.minY + offset, width: area.width, height: height)
    }
    private func borderedArea(of bounds: CGRect, member: String) -> CGRect {
        let insets: (side: CGFloat, top: CGFloat, bottom: CGFloat)
        switch borderStyle {
        case BorderStyle.none: return bounds
        case .line: insets = (2, 2, 2)
        case .bezel: insets = (7, 4, 1)
        case .roundedRect: insets = (7, 2, 2)
        default: nashiUnimplemented(member)
        }
        if bounds.size == .zero { return bounds }
        let scale = window?.screen.scale ?? UIScreen.main.scale
        // Edges that would cross meet half way, on the pixels around that place.
        func span(_ start: CGFloat, _ length: CGFloat, _ low: CGFloat, _ high: CGFloat) -> (CGFloat, CGFloat) {
            guard length < low + high else { return (start + low, length - low - high) }
            let middle = (start + (low + length - high) / 2) * scale
            return (middle.rounded(.down) / scale, (middle.rounded(.up) - middle.rounded(.down)) / scale)
        }
        let (x, width) = span(bounds.minX, bounds.width, insets.side, insets.side)
        let (y, height) = span(bounds.minY, bounds.height, insets.top, insets.bottom)
        return CGRect(x: x, y: y, width: width, height: height)
    }

    // The sublayer that holds what the field draws, above a subclass's draw(_:) and below its subviews.
    private var contentLayer: CALayer?
    private var dotsLayer: CALayer?
    internal override var privateSublayer: CALayer? { contentLayer }
    // Set for a field whose owner shows the text and the insertion point itself.
    internal var isContentHosted = false { didSet { setNeedsLayout() } }
    open weak var delegate: (any UITextFieldDelegate)?
    private var storedText = ""
    private var cursor = 0
    private var selectionEnd: Int?
    private var editingViews: FieldEditingViews?
    internal var hosting: HostedTextHosting?
    internal var storedKeyboardType = UIKeyboardType.default
    internal var storedReturnKeyType = UIReturnKeyType.default
    internal var storedAutocapitalizationType = UITextAutocapitalizationType.sentences

    private func singleLine(_ text: String) -> String {
        String(text.map { character in
            switch character {
            case "\r", "\n", "\r\n": return " "
            default: return character
            }
        })
    }
    open var text: String? {
        get { storedText }
        set {
            storedText = singleLine(newValue ?? "")
            cursor = isFirstResponder ? storedText.count : 0
            selectionEnd = nil
            setNeedsLayout()
        }
    }
    internal override var focusEligibility: Bool {
        isEnabled && (delegate?.textFieldShouldBeginEditing?(self) ?? true)
    }
    internal override var focusResignationEligibility: Bool {
        delegate?.textFieldShouldEndEditing?(self) ?? true
    }
    internal override func enabledDidChange() {
        setNeedsLayout()
        if !isEnabled, isFirstResponder, canResignFirstResponder, isFirstResponder {
            _ = resignFirstResponder()
        }
    }
    internal override func didAcquireFocus() {
        cursor = storedText.count
        selectionEnd = nil
        if editingViews == nil && !isContentHosted {
            let views = FieldEditingViews()
            editingViews = views
            addSubview(views)
        }
        hosting?.gainedFocus()
    }

    internal func moveSecureInsertionPoint(to point: CGPoint) {
        guard isSecureTextEntry, isFirstResponder, isEnabled, !isContentHosted,
              let offset = secureInsertionOffset(at: point, count: storedText.count,
                                                 selectionEnd: selectionEnd ?? cursor) else { return }
        cursor = offset
        selectionEnd = nil
        setNeedsLayout()
    }
    open var beginningOfDocument: UITextPosition { FieldTextPosition(field: self, offset: 0) }
    open var endOfDocument: UITextPosition {
        FieldTextPosition(field: self, offset: storedText.utf16.count)
    }

    open func caretRect(for position: UITextPosition) -> CGRect {
        guard let position = position as? FieldTextPosition, position.field === self,
              position.offset >= 0, position.offset <= storedText.utf16.count else { return .null }
        return insertionRect(at: characterOffset(at: position.offset),
                             scrollTo: isFirstResponder ? selectionEnd ?? cursor : nil)
    }

    open func position(from position: UITextPosition, offset: Int) -> UITextPosition? {
        guard let position = position as? FieldTextPosition, position.field === self else { return nil }
        let (value, overflow) = position.offset.addingReportingOverflow(offset)
        guard !overflow, value >= 0, value <= storedText.utf16.count else { return nil }
        return FieldTextPosition(field: self, offset: value)
    }

    open func textRange(from fromPosition: UITextPosition, to toPosition: UITextPosition) -> UITextRange? {
        guard let from = fromPosition as? FieldTextPosition, from.field === self,
              let to = toPosition as? FieldTextPosition, to.field === self,
              max(from.offset, to.offset) <= storedText.utf16.count else { return nil }
        return FieldTextRange(from, to)
    }

    open var selectedTextRange: UITextRange? {
        get {
            let first = FieldTextPosition(field: self, offset: storedText.prefix(cursor).utf16.count)
            let last = FieldTextPosition(field: self, offset: storedText.prefix(selectionEnd ?? cursor).utf16.count)
            return FieldTextRange(first, last)
        }
        set {
            if let newValue {
                guard let range = newValue as? FieldTextRange,
                      let first = range.start as? FieldTextPosition, first.field === self,
                      let last = range.end as? FieldTextPosition, last.field === self,
                      last.offset <= storedText.utf16.count else { return }
                cursor = characterOffset(at: first.offset)
                selectionEnd = characterOffset(at: last.offset)
            } else {
                selectionEnd = nil
            }
            setNeedsLayout()
        }
    }

    private func characterOffset(at utf16Offset: Int) -> Int {
        var remaining = utf16Offset
        var offset = 0
        for character in storedText {
            remaining -= String(character).utf16.count
            if remaining < 0 { break }
            offset += 1
        }
        return offset
    }

    open var hasText: Bool { !storedText.isEmpty }

    open func insertText(_ text: String) {
        replaceText(from: cursor, to: selectionEnd ?? cursor, with: singleLine(text))
    }

    open func deleteBackward() {
        if let selectionEnd, selectionEnd > cursor {
            replaceText(from: cursor, to: selectionEnd, with: "")
        } else if cursor > 0 {
            replaceText(from: cursor - 1, to: cursor, with: "")
        }
    }

    private func replaceText(from start: Int, to end: Int, with insertion: String) {
        let first = storedText.index(storedText.startIndex, offsetBy: start)
        let last = storedText.index(first, offsetBy: end - start)
        let prefix = String(storedText[..<first]) + insertion
        storedText = prefix + storedText[last...]
        cursor = min(prefix.count, storedText.count)
        selectionEnd = nil
        setNeedsLayout()
        hosting?.textWasEdited()
    }

    internal override func focusDidChange() {
        setNeedsLayout()
        if window?.focusedResponder !== self { hosting?.lostFocus() }
    }
    internal override func tintDidChange() { setNeedsLayout() }
    internal override func userInterfaceStyleDidChange() {
        super.userInterfaceStyleDidChange()
        setNeedsLayout()
    }
    internal override func layoutBackingContents() {
        // Every app callback runs before the layers change.
        editingViews?.isHidden = isContentHosted
        let selected = isFirstResponder ? cursor..<(selectionEnd ?? cursor) : nil
        let picture = isContentHosted ? nil : contentImage(selection: selected, editingViews: editingViews)
        guard let picture else {
            contentLayer?.removeFromSuperlayer()
            contentLayer = nil
            dotsLayer = nil
            return
        }
        let target = contentLayer ?? CALayer()
        if contentLayer == nil {
            contentLayer = target
            layer.insertSublayer(target, at: 0)
        }
        target.frame = bounds
        target.contentsScale = picture.scale
        target.contents = picture.image
        guard let dots = picture.dots else {
            dotsLayer?.removeFromSuperlayer()
            dotsLayer = nil
            return
        }
        let over = dotsLayer ?? CALayer()
        if dotsLayer == nil {
            dotsLayer = over
            target.addSublayer(over)
        }
        over.frame = CGRect(origin: .zero, size: bounds.size)
        over.contentsScale = picture.scale
        over.contents = dots
    }

    internal override func setHierarchyPictureContents(_ draws: Bool) {
        dotsLayer?.isHidden = draws
        super.setHierarchyPictureContents(draws)
    }
}

@MainActor
@objc(UITextFieldDelegate)
public protocol UITextFieldDelegate: NSObjectProtocol {
    @objc(textFieldShouldBeginEditing:)
    optional func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool

    @objc(textFieldDidBeginEditing:)
    optional func textFieldDidBeginEditing(_ textField: UITextField)

    @objc(textFieldShouldEndEditing:)
    optional func textFieldShouldEndEditing(_ textField: UITextField) -> Bool

    @objc(textFieldDidEndEditing:reason:)
    optional func textFieldDidEndEditing(_ textField: UITextField, reason: UITextField.DidEndEditingReason)

    @objc(textFieldDidEndEditing:)
    optional func textFieldDidEndEditing(_ textField: UITextField)

    @objc(textFieldShouldClear:)
    optional func textFieldShouldClear(_ textField: UITextField) -> Bool

    @objc(textFieldShouldReturn:)
    optional func textFieldShouldReturn(_ textField: UITextField) -> Bool

    @objc(textField:shouldChangeCharactersInRange:replacementString:)
    optional func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool

    @objc(textField:shouldChangeCharactersInRanges:replacementString:)
    optional func textField(_ textField: UITextField, shouldChangeCharactersInRanges ranges: [NSValue], replacementString string: String) -> Bool

    @objc(textFieldDidChangeSelection:)
    optional func textFieldDidChangeSelection(_ textField: UITextField)
}

@MainActor
@objc(UITextView)
open class UITextView: UIScrollView, UIKeyInput {
    public override init(frame: CGRect) { nashiUnimplemented("UITextView.init(frame:)") }
    // For the views of a subclass in this module that carries its own text.
    internal init(hostedFrame: CGRect) { super.init(frame: hostedFrame) }
    public required init?(coder: NSCoder) { nashiUnimplemented("UITextView.init(coder:)") }

    open var text: String! {
        get { nashiUnimplemented("UITextView.text") }
        set { nashiUnimplemented("UITextView.text") }
    }

    open var hasText: Bool { nashiUnimplemented("UITextView.hasText") }
    open func insertText(_ text: String) { nashiUnimplemented("UITextView.insertText(_:)") }
    open func deleteBackward() { nashiUnimplemented("UITextView.deleteBackward()") }
}
