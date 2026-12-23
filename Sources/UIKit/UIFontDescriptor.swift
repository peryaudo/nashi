// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UIFontDescriptor.md. The bodies that answer were written for
// docs/spec/UIKit/UIFontTextStyles.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@objc(UIFontDescriptor)
open class UIFontDescriptor: NSObject, NSCopying, NSSecureCoding, @unchecked Sendable {
    internal let font: UIFont
    private let convertedTraits: SymbolicTraits?

    internal init(font: UIFont, convertedTraits: SymbolicTraits? = nil) {
        self.font = font
        self.convertedTraits = convertedTraits
        super.init()
    }

    public init(fontAttributes attributes: [UIFontDescriptor.AttributeName: Any] = [:]) {
        nashiUnimplemented("UIFontDescriptor.init(fontAttributes:)")
    }
    public override convenience init() { nashiUnimplemented("UIFontDescriptor.init()") }
    public init(name fontName: String, size: CGFloat) { nashiUnimplemented("UIFontDescriptor.init(name:size:)") }
    public init(name fontName: String, matrix: CGAffineTransform) { nashiUnimplemented("UIFontDescriptor.init(name:matrix:)") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIFontDescriptor.init(coder:)") }

    open class func preferredFontDescriptor(withTextStyle style: UIFont.TextStyle) -> UIFontDescriptor {
        nashiUnimplemented("UIFontDescriptor.preferredFontDescriptor(withTextStyle:)")
    }
    open class func preferredFontDescriptor(
        withTextStyle style: UIFont.TextStyle, compatibleWith traitCollection: UITraitCollection?
    ) -> UIFontDescriptor {
        nashiUnimplemented("UIFontDescriptor.preferredFontDescriptor(withTextStyle:compatibleWith:)")
    }

    open var pointSize: CGFloat { font.pointSize }
    open var postscriptName: String { font.fontName }
    open var symbolicTraits: UIFontDescriptor.SymbolicTraits { convertedTraits ?? font.traits }
    open func withSymbolicTraits(_ symbolicTraits: UIFontDescriptor.SymbolicTraits) -> UIFontDescriptor? {
        guard symbolicTraits.subtracting([.traitBold, .traitItalic]).isEmpty else {
            nashiUnimplemented("UIFontDescriptor.withSymbolicTraits(_:)")
        }
        guard let variant = font.withTraits(symbolicTraits) else { return nil }
        var traits = variant.traits
        // S21/S23: an intermediate system descriptor normally carries
        // bit 14. The complete style domain also records these exceptions.
        if font.isSystem {
            let combined: SymbolicTraits = [.traitBold, .traitItalic]
            switch (font.style, symbolicTraits) {
            case (.largeTitle, .traitItalic):
                traits = .traitItalic
            case (.largeTitle, combined),
                 (.footnote, combined),
                 (.subheadline, combined):
                traits = .traitItalic
            default:
                traits.formUnion(SymbolicTraits(rawValue: 1 << 14))
            }
        }
        return UIFontDescriptor(font: variant, convertedTraits: traits)
    }

    open func addingAttributes(_ attributes: [UIFontDescriptor.AttributeName: Any] = [:]) -> UIFontDescriptor {
        nashiUnimplemented("UIFontDescriptor.addingAttributes(_:)")
    }
    open func withDesign(_ design: UIFontDescriptor.SystemDesign) -> UIFontDescriptor? {
        nashiUnimplemented("UIFontDescriptor.withDesign(_:)")
    }
    open func withFamily(_ newFamily: String) -> UIFontDescriptor {
        nashiUnimplemented("UIFontDescriptor.withFamily(_:)")
    }
    open func withFace(_ newFace: String) -> UIFontDescriptor {
        nashiUnimplemented("UIFontDescriptor.withFace(_:)")
    }
    open func withMatrix(_ matrix: CGAffineTransform) -> UIFontDescriptor {
        nashiUnimplemented("UIFontDescriptor.withMatrix(_:)")
    }
    open func withSize(_ newPointSize: CGFloat) -> UIFontDescriptor {
        nashiUnimplemented("UIFontDescriptor.withSize(_:)")
    }

    open func matchingFontDescriptors(
        withMandatoryKeys mandatoryKeys: Set<UIFontDescriptor.AttributeName>?
    ) -> [UIFontDescriptor] {
        nashiUnimplemented("UIFontDescriptor.matchingFontDescriptors(withMandatoryKeys:)")
    }
    open var fontAttributes: [UIFontDescriptor.AttributeName: Any] { nashiUnimplemented("UIFontDescriptor.fontAttributes") }
    open var matrix: CGAffineTransform { nashiUnimplemented("UIFontDescriptor.matrix") }
    open func object(forKey anAttribute: UIFontDescriptor.AttributeName) -> Any? {
        nashiUnimplemented("UIFontDescriptor.object(forKey:)")
    }

    open class var supportsSecureCoding: Bool { nashiUnimplemented("UIFontDescriptor.supportsSecureCoding") }
    open func encode(with coder: NSCoder) {
        nashiUnimplemented("UIFontDescriptor.encode(with:)")
    }
    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("UIFontDescriptor.copy(with:)")
    }
    open override func isEqual(_ object: Any?) -> Bool {
        nashiUnimplemented("UIFontDescriptor.isEqual(_:)")
    }
    open override var hash: Int { nashiUnimplemented("UIFontDescriptor.hash") }
}

extension UIFontDescriptor {
    @frozen public struct SymbolicTraits: OptionSet, Sendable, BitwiseCopyable {
        public init(rawValue: UInt32) { self.rawValue = rawValue }
        public let rawValue: UInt32

        public static var traitItalic: SymbolicTraits { SymbolicTraits(rawValue: 1) }
        public static var traitBold: SymbolicTraits { SymbolicTraits(rawValue: 2) }
        public static var traitExpanded: SymbolicTraits {
            nashiUnimplemented("UIFontDescriptor.SymbolicTraits.traitExpanded")
        }
        public static var traitCondensed: SymbolicTraits {
            nashiUnimplemented("UIFontDescriptor.SymbolicTraits.traitCondensed")
        }
        public static var traitMonoSpace: SymbolicTraits {
            nashiUnimplemented("UIFontDescriptor.SymbolicTraits.traitMonoSpace")
        }
        public static var traitVertical: SymbolicTraits {
            nashiUnimplemented("UIFontDescriptor.SymbolicTraits.traitVertical")
        }
        public static var traitUIOptimized: SymbolicTraits {
            nashiUnimplemented("UIFontDescriptor.SymbolicTraits.traitUIOptimized")
        }
        public static var traitTightLeading: SymbolicTraits {
            nashiUnimplemented("UIFontDescriptor.SymbolicTraits.traitTightLeading")
        }
        public static var traitLooseLeading: SymbolicTraits {
            nashiUnimplemented("UIFontDescriptor.SymbolicTraits.traitLooseLeading")
        }
        public static var classMask: SymbolicTraits { nashiUnimplemented("UIFontDescriptor.SymbolicTraits.classMask") }
        public static var classOldStyleSerifs: SymbolicTraits {
            nashiUnimplemented("UIFontDescriptor.SymbolicTraits.classOldStyleSerifs")
        }
        public static var classTransitionalSerifs: SymbolicTraits {
            nashiUnimplemented("UIFontDescriptor.SymbolicTraits.classTransitionalSerifs")
        }
        public static var classModernSerifs: SymbolicTraits {
            nashiUnimplemented("UIFontDescriptor.SymbolicTraits.classModernSerifs")
        }
        public static var classClarendonSerifs: SymbolicTraits {
            nashiUnimplemented("UIFontDescriptor.SymbolicTraits.classClarendonSerifs")
        }
        public static var classSlabSerifs: SymbolicTraits {
            nashiUnimplemented("UIFontDescriptor.SymbolicTraits.classSlabSerifs")
        }
        public static var classFreeformSerifs: SymbolicTraits {
            nashiUnimplemented("UIFontDescriptor.SymbolicTraits.classFreeformSerifs")
        }
        public static var classSansSerif: SymbolicTraits {
            nashiUnimplemented("UIFontDescriptor.SymbolicTraits.classSansSerif")
        }
        public static var classOrnamentals: SymbolicTraits {
            nashiUnimplemented("UIFontDescriptor.SymbolicTraits.classOrnamentals")
        }
        public static var classScripts: SymbolicTraits {
            nashiUnimplemented("UIFontDescriptor.SymbolicTraits.classScripts")
        }
        public static var classSymbolic: SymbolicTraits {
            nashiUnimplemented("UIFontDescriptor.SymbolicTraits.classSymbolic")
        }
    }

    public typealias Class = Int

    public struct AttributeName: RawRepresentable, Hashable, Sendable {
        public init(rawValue: String) { nashiUnimplemented("UIFontDescriptor.AttributeName.init(rawValue:)") }
        public let rawValue: String

        public static var cascadeList: AttributeName {
            nashiUnimplemented("UIFontDescriptor.AttributeName.cascadeList")
        }
        public static var characterSet: AttributeName {
            nashiUnimplemented("UIFontDescriptor.AttributeName.characterSet")
        }
        public static var face: AttributeName { nashiUnimplemented("UIFontDescriptor.AttributeName.face") }
        public static var family: AttributeName { nashiUnimplemented("UIFontDescriptor.AttributeName.family") }
        public static var featureSettings: AttributeName {
            nashiUnimplemented("UIFontDescriptor.AttributeName.featureSettings")
        }
        public static var fixedAdvance: AttributeName {
            nashiUnimplemented("UIFontDescriptor.AttributeName.fixedAdvance")
        }
        public static var matrix: AttributeName { nashiUnimplemented("UIFontDescriptor.AttributeName.matrix") }
        public static var name: AttributeName { nashiUnimplemented("UIFontDescriptor.AttributeName.name") }
        public static var size: AttributeName { nashiUnimplemented("UIFontDescriptor.AttributeName.size") }
        public static var textStyle: AttributeName { nashiUnimplemented("UIFontDescriptor.AttributeName.textStyle") }
        public static var traits: AttributeName { nashiUnimplemented("UIFontDescriptor.AttributeName.traits") }
        public static var visibleName: AttributeName {
            nashiUnimplemented("UIFontDescriptor.AttributeName.visibleName")
        }
    }

    public struct TraitKey: RawRepresentable, Hashable, Sendable {
        public init(rawValue: String) { nashiUnimplemented("UIFontDescriptor.TraitKey.init(rawValue:)") }
        public let rawValue: String

        public static var slant: TraitKey { nashiUnimplemented("UIFontDescriptor.TraitKey.slant") }
        public static var symbolic: TraitKey { nashiUnimplemented("UIFontDescriptor.TraitKey.symbolic") }
        public static var weight: TraitKey { nashiUnimplemented("UIFontDescriptor.TraitKey.weight") }
        public static var width: TraitKey { nashiUnimplemented("UIFontDescriptor.TraitKey.width") }
    }

    public struct FeatureKey: RawRepresentable, Hashable, Sendable {
        public init(rawValue: String) { nashiUnimplemented("UIFontDescriptor.FeatureKey.init(rawValue:)") }
        public init(_ rawValue: String) { nashiUnimplemented("UIFontDescriptor.FeatureKey.init(_:)") }
        public let rawValue: String

        public static var type: FeatureKey { nashiUnimplemented("UIFontDescriptor.FeatureKey.type") }
        public static var selector: FeatureKey { nashiUnimplemented("UIFontDescriptor.FeatureKey.selector") }
        @available(iOS, deprecated: 15.0)
        public static var featureIdentifier: FeatureKey {
            nashiUnimplemented("UIFontDescriptor.FeatureKey.featureIdentifier")
        }
        @available(iOS, deprecated: 15.0)
        public static var typeIdentifier: FeatureKey {
            nashiUnimplemented("UIFontDescriptor.FeatureKey.typeIdentifier")
        }
    }

    public struct SystemDesign: RawRepresentable, Hashable, Sendable {
        public init(rawValue: String) { nashiUnimplemented("UIFontDescriptor.SystemDesign.init(rawValue:)") }
        public let rawValue: String

        public static var `default`: SystemDesign { nashiUnimplemented("UIFontDescriptor.SystemDesign.default") }
        public static var rounded: SystemDesign { nashiUnimplemented("UIFontDescriptor.SystemDesign.rounded") }
        public static var monospaced: SystemDesign { nashiUnimplemented("UIFontDescriptor.SystemDesign.monospaced") }
        public static var serif: SystemDesign { nashiUnimplemented("UIFontDescriptor.SystemDesign.serif") }
    }
}
