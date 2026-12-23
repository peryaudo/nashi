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

    @objc(UITextFieldBorderStyle)
    @frozen public enum BorderStyle: Int, Sendable, BitwiseCopyable {
        case none, line, bezel, roundedRect

        // Only the raw value of `none` is recorded.
        public init?(rawValue: Int) {
            guard rawValue == 0 else { nashiUnimplemented("UITextField.BorderStyle.init(rawValue:)") }
            self = .none
        }
        public var rawValue: Int {
            guard self == .none else { nashiUnimplemented("UITextField.BorderStyle.rawValue") }
            return 0
        }
    }

    open var placeholder: String? { didSet { setNeedsLayout() } }
    private var storedFont: UIFont?
    open var font: UIFont? {
        get { storedFont ?? UIFont.preferredFont(forTextStyle: .body) }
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
        let area = borderedArea(of: bounds, member: "UITextField.placeholderRect(forBounds:)")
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
        case .none: return bounds
        case .line: insets = (2, 2, 2)
        case .bezel: insets = (7, 4, 1)
        case .roundedRect: insets = (7, 2, 2)
        }
        // Insets that meet leave nothing in the middle. Where the uneven ones of a bezel
        // meet in a height above zero is not recorded.
        let side = min(insets.side, bounds.width / 2)
        var top = insets.top, bottom = insets.bottom
        if bounds.height < top + bottom {
            guard top == bottom || bounds.height == 0 else { nashiUnimplemented(member) }
            top = bounds.height / 2
            bottom = top
        }
        return CGRect(x: bounds.minX + side, y: bounds.minY + top,
                      width: bounds.width - 2 * side, height: bounds.height - top - bottom)
    }

    // The sublayer that holds what the field draws, above a subclass's draw(_:) and below its subviews.
    private var contentLayer: CALayer?
    internal override var privateSublayer: CALayer? { contentLayer }
    // Set for a field whose owner shows the text and the insertion point itself.
    internal var isContentHosted = false { didSet { setNeedsLayout() } }
    open weak var delegate: (any UITextFieldDelegate)?
    private var storedText = ""
    private var cursor = 0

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
        if !isEnabled, isFirstResponder, canResignFirstResponder, isFirstResponder {
            _ = resignFirstResponder()
        }
    }
    internal override func didAcquireFocus() {
        cursor = storedText.count
    }
    open var hasText: Bool { !storedText.isEmpty }
    open func insertText(_ text: String) {
        let insertion = singleLine(text)
        let index = storedText.index(storedText.startIndex, offsetBy: cursor)
        let prefix = String(storedText[..<index]) + insertion
        storedText = prefix + storedText[index...]
        cursor = min(prefix.count, storedText.count)
        setNeedsLayout()
    }
    open func deleteBackward() {
        guard cursor > 0 else { return }
        let index = storedText.index(storedText.startIndex, offsetBy: cursor)
        storedText.remove(at: storedText.index(before: index))
        cursor = min(cursor - 1, storedText.count)
        setNeedsLayout()
    }

    internal override func focusDidChange() { setNeedsLayout() }
    internal override func tintDidChange() { setNeedsLayout() }
    internal override func userInterfaceStyleDidChange() {
        super.userInterfaceStyleDidChange()
        setNeedsLayout()
    }
    internal override func layoutBackingContents() {
        // Every app callback runs before the layers change.
        let image = isContentHosted ? nil : contentImage(cursor: isFirstResponder ? cursor : nil)
        guard let image else {
            contentLayer?.removeFromSuperlayer()
            contentLayer = nil
            return
        }
        let target = contentLayer ?? CALayer()
        if contentLayer == nil {
            contentLayer = target
            layer.insertSublayer(target, at: 0)
        }
        target.frame = bounds
        target.contentsScale = image.scale
        target.contents = image.image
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
    public required init?(coder: NSCoder) { nashiUnimplemented("UITextView.init(coder:)") }

    open var text: String! {
        get { nashiUnimplemented("UITextView.text") }
        set { nashiUnimplemented("UITextView.text") }
    }

    open var hasText: Bool { nashiUnimplemented("UITextView.hasText") }
    open func insertText(_ text: String) { nashiUnimplemented("UITextView.insertText(_:)") }
    open func deleteBackward() { nashiUnimplemented("UITextView.deleteBackward()") }
}
