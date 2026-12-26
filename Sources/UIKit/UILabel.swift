// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UINavigationController.md. What is left out is in
// docs/known-gaps/UIKit/UINavigationController.md.
import Foundation
import CoreGraphics
internal import NashiRuntime
internal import NashiFontBackend
import QuartzCore

@_silgen_name("_NashiFillGlyphOutlines")
internal func nashiFillGlyphOutlines(_ context: CGContext, _ commands: [(UInt8, [CGPoint])])

// The line's glyphs from the context's origin on the baseline, y up, in the current fill color.
@MainActor
internal func nashiFillText(_ line: String, font: UIFont, in context: CGContext, member: String) {
    // Text with a character no face has draws the font's own glyphs, missing ones included.
    let runs = font.runs(line) ?? [(font.face, line)]
    for run in runs {
        let ratio = font.pointSize / CGFloat(run.face.units)
        context.saveGState()
        context.scaleBy(x: ratio, y: ratio)
        nashiFillGlyphOutlines(context, run.face.outlines(run.text))
        context.restoreGState()
        if runs.count > 1 {
            context.translateBy(x: run.face.measure(run.text, member: member).0 * ratio, y: 0)
        }
    }
}

/// Text and font storage, with single-line drawing for labels configured by their owner.
@MainActor
@objc(UILabel)
open class UILabel: UIView {
    fileprivate var drawingColor: UIColor? {
        didSet {
            if drawingColor == nil { layer.contents = nil }
            setNeedsLayout()
        }
    }
    internal var isNavigationTitle = false
    // Its layer holds no text outside the picture of the screen (a back button's title).
    internal var drawsInScreenPicture = false
    internal override var accessibilityDefaults: AccessibilityDefaults {
        return AccessibilityDefaults(isElement: text?.isEmpty == false, label: text,
                                     traits: isNavigationTitle ? .header : .staticText)
    }

    public override init(frame: CGRect) {
        drawingColor = nil
        storedTextColor = .label
        super.init(frame: frame)
        // Unlike a plain view's nil (docs/spec/UIKit/UIView.md).
        backgroundColor = .clear
    }
    public required init?(coder: NSCoder) { nashiUnimplemented("UILabel.init(coder:)") }
    // Convenience, so that an app's subclass inherits `init()`: an internal designated initializer
    // is one a subclass in another module cannot inherit.
    internal convenience init(navigationFrame: CGRect, drawingColor: UIColor? = nil) {
        self.init(frame: navigationFrame)
        backgroundColor = nil
        self.drawingColor = drawingColor
        storedTextColor = drawingColor ?? .label
    }
    open var text: String? { didSet { if drawingColor != nil { setNeedsLayout() } } }
    fileprivate var storedTextColor: UIColor
    open var textColor: UIColor! {
        get { storedTextColor }
        set {
            storedTextColor = newValue ?? .label
            if drawingColor != nil { drawingColor = storedTextColor }
        }
    }
    private var storedFont = UIFont.systemFont(ofSize: 17)
    open var font: UIFont! {
        get { storedFont }
        set {
            storedFont = newValue ?? UIFont.systemFont(ofSize: 17)
            if drawingColor != nil { setNeedsLayout() }
        }
    }

    internal override func userInterfaceStyleDidChange() {
        super.userInterfaceStyleDidChange()
        if drawingColor != nil { setNeedsLayout() }
    }

    internal override func layoutBackingContents() {
        guard let drawingColor else { return }
        layer.contents = nil
        drawText(in: drawingColor)
    }

    private func drawText(in color: UIColor) {
        guard let text, !text.isEmpty, !bounds.isEmpty, font.pointSize.isFinite, font.pointSize > 0 else { return }
        let scale = window?.screen.scale ?? UIScreen.main.scale
        guard let width = Int(exactly: ceil(bounds.width * scale)),
              let height = Int(exactly: ceil(bounds.height * scale)),
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
        let line = String(text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).first ?? "")
        context.scaleBy(x: scale, y: scale)
        context.setFillColor(color.resolvedColor(with: styleTraits).cgColor)
        context.translateBy(x: 0, y: (bounds.height - font.ascender - font.descender) / 2)
        // A label with a character no face has draws the font's own glyphs, missing ones included.
        nashiFillText(line, font: font, in: context, member: "UILabel text drawing")
        layer.contentsScale = scale
        layer.contents = context.makeImage()
    }

    internal var includesTextInSessionSnapshot: Bool { type(of: self) == UILabel.self }

    internal override func setScreenPictureContents(_ shows: Bool) {
        if drawsInScreenPicture {
            layer.contents = nil
            if shows { drawText(in: textColor) }
        }
        super.setScreenPictureContents(shows)
    }
}

// A label that its owner draws, as the tab bar's titles and badges: its text color is the one drawn.
@_silgen_name("_NashiMakeDrawnLabel")
@usableFromInline
@MainActor
internal func nashiMakeDrawnLabel(_ frame: CGRect) -> UILabel {
    UILabel(navigationFrame: frame, drawingColor: .label)
}

// The tab bar's titles and badges: UIKit's recorded tree of an app holds no public label there.
private final class TabBarLabel: UILabel {
    override var includesTextInSessionSnapshot: Bool { true }
}

@_silgen_name("_NashiMakeTabBarLabel")
@usableFromInline
@MainActor
internal func nashiMakeTabBarLabel(_ frame: CGRect) -> UILabel {
    TabBarLabel(navigationFrame: frame, drawingColor: .label)
}

// Nashi-owned Swift ABI entry point for the hosted navigation bar in SwiftUI.
@_silgen_name("_NashiMakeNavigationLabel")
@usableFromInline
@MainActor
internal func nashiMakeNavigationLabel(_ frame: CGRect) -> UILabel {
    let label = UILabel(navigationFrame: frame, drawingColor: .label)
    label.isNavigationTitle = true
    return label
}

// Search placeholders use a dedicated internal label in the hosted field. Showing the query, it is no element:
// docs/spec/UIKit/AccessibilityBasics.md, D2.
@MainActor private final class SearchPlaceholderLabel: UILabel {
    // The darkest point of a prompt in the light style (SearchableField memo, "The placeholder's drawing").
    // The dark style is not observed; the secondary label stays readable on the dark field.
    static let promptColor = UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor.secondaryLabel.resolvedColor(with: traits)
            : UIColor(red: 113 / 255, green: 113 / 255, blue: 115 / 255, alpha: 1)
    }
    var showsQuery = false
    override var accessibilityDefaults: AccessibilityDefaults {
        showsQuery ? AccessibilityDefaults() : super.accessibilityDefaults
    }
}

@_silgen_name("_NashiMakeSearchLabel")
@usableFromInline
@MainActor
internal func nashiMakeSearchLabel(_ frame: CGRect) -> UILabel {
    let label = SearchPlaceholderLabel(navigationFrame: frame, drawingColor: SearchPlaceholderLabel.promptColor)
    // The color a prompt's label reports differs from the one its pixels have (SearchableField memo).
    label.storedTextColor = .secondaryLabel
    return label
}

@_silgen_name("_NashiSetSearchLabelShowsQuery")
@usableFromInline
@MainActor
internal func nashiSetSearchLabelShowsQuery(_ label: UILabel, _ showsQuery: Bool) {
    guard let label = label as? SearchPlaceholderLabel, label.showsQuery != showsQuery else { return }
    label.showsQuery = showsQuery
    label.storedTextColor = showsQuery ? .label : .secondaryLabel
    label.drawingColor = showsQuery ? .label : SearchPlaceholderLabel.promptColor
}

@_silgen_name("_NashiMakeRefreshStatusLabel")
@usableFromInline
@MainActor
internal func nashiMakeRefreshStatusLabel(_ frame: CGRect) -> UILabel {
    let label = UILabel(navigationFrame: frame)
    label.initialContentAlpha = 0
    return label
}
