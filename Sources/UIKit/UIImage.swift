// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics
import NashiUIKitTypes
import ImageIO
internal import NashiRuntime

// docs/spec/UIKit/UIImage.md, D1–D10 and U1–U10, U50–U52.
@objc(UIImage)
open class UIImage: NSObject, NSSecureCoding, NSItemProviderReading, NSItemProviderWriting, @unchecked Sendable {
    // Type references from the UIImage inventory; their own member inventories remain open.
    open class Configuration: NSObject {}
    open class SymbolConfiguration: Configuration {}
    public struct DynamicRange {
        private init() { nashiUnimplemented("UIImage.DynamicRange.init()") }
    }

    @frozen public struct Orientation: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public static let up = Self(rawValue: 0)!
        public static let down = Self(rawValue: 1)!
        public static let left = Self(rawValue: 2)!
        public static let right = Self(rawValue: 3)!
        public static let upMirrored = Self(rawValue: 4)!
        public static let downMirrored = Self(rawValue: 5)!
        public static let leftMirrored = Self(rawValue: 6)!
        public static let rightMirrored = Self(rawValue: 7)!
    }

    @frozen public struct RenderingMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public static let automatic = Self(rawValue: 0)!
        public static let alwaysOriginal = Self(rawValue: 1)!
        public static let alwaysTemplate = Self(rawValue: 2)!
    }

    @frozen public struct ResizingMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public static let tile = Self(rawValue: 0)!
        public static let stretch = Self(rawValue: 1)!
    }

    // Other documented constructors and operations are outside the bitmap construction slice.
    public init?(named name: String) { nashiUnimplemented("UIImage.init(named:)") }
    public init?(named name: String, in bundle: Bundle?, compatibleWith traitCollection: UITraitCollection?) { nashiUnimplemented("UIImage.init(named:in:compatibleWith:)") }
    public init?(named name: String, in bundle: Bundle?, with configuration: Configuration?) { nashiUnimplemented("UIImage.init(named:in:with:)") }
    public convenience init?(named name: String, in bundle: Bundle? = nil, variableValue: Double, configuration: Configuration? = nil) { nashiUnimplemented("UIImage.init(named:in:variableValue:configuration:)") }
    public required convenience init(imageLiteralResourceName name: String) { nashiUnimplemented("UIImage.init(imageLiteralResourceName:)") }
    public init?(systemName name: String) { nashiUnimplemented("UIImage.init(systemName:)") }
    public init?(systemName name: String, compatibleWith traitCollection: UITraitCollection?) { nashiUnimplemented("UIImage.init(systemName:compatibleWith:)") }
    public init?(systemName name: String, withConfiguration configuration: Configuration?) { nashiUnimplemented("UIImage.init(systemName:withConfiguration:)") }
    public convenience init?(systemName name: String, variableValue: Double, configuration: Configuration? = nil) { nashiUnimplemented("UIImage.init(systemName:variableValue:configuration:)") }
    public init?(contentsOfFile path: String) { nashiUnimplemented("UIImage.init(contentsOfFile:)") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIImage.init(coder:)") }
    open class var supportsSecureCoding: Bool { nashiUnimplemented("UIImage.supportsSecureCoding") }
    open func encode(with coder: NSCoder) { nashiUnimplemented("UIImage.encode(with:)") }
    open class var readableTypeIdentifiersForItemProvider: [String] { nashiUnimplemented("UIImage.readableTypeIdentifiersForItemProvider") }
    open class var writableTypeIdentifiersForItemProvider: [String] { nashiUnimplemented("UIImage.writableTypeIdentifiersForItemProvider") }
    open class func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self { nashiUnimplemented("UIImage.object(withItemProviderData:typeIdentifier:)") }
    open func loadData(withTypeIdentifier typeIdentifier: String, forItemProviderCompletionHandler completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress? { nashiUnimplemented("UIImage.loadData(withTypeIdentifier:forItemProviderCompletionHandler:)") }
    open class func animatedImageNamed(_ name: String, duration: TimeInterval) -> UIImage? { nashiUnimplemented("UIImage.animatedImageNamed(_:duration:)") }
    open class func animatedImage(with images: [UIImage], duration: TimeInterval) -> UIImage? { nashiUnimplemented("UIImage.animatedImage(with:duration:)") }
    open class func animatedResizableImageNamed(_ name: String, capInsets: UIEdgeInsets, duration: TimeInterval) -> UIImage? { nashiUnimplemented("UIImage.animatedResizableImageNamed(_:capInsets:duration:)") }
    open class func animatedResizableImageNamed(_ name: String, capInsets: UIEdgeInsets, resizingMode: ResizingMode, duration: TimeInterval) -> UIImage? { nashiUnimplemented("UIImage.animatedResizableImageNamed(_:capInsets:resizingMode:duration:)") }
    open func preparingForDisplay() -> UIImage? { nashiUnimplemented("UIImage.preparingForDisplay()") }
    open func prepareForDisplay(completionHandler: @escaping @Sendable (UIImage?) -> Void) { nashiUnimplemented("UIImage.prepareForDisplay(completionHandler:)") }
    open func byPreparingForDisplay() async -> UIImage? { nashiUnimplemented("UIImage.byPreparingForDisplay()") }
    open func preparingThumbnail(of size: CGSize) -> UIImage? { nashiUnimplemented("UIImage.preparingThumbnail(of:)") }
    open func prepareThumbnail(of size: CGSize, completionHandler: @escaping @Sendable (UIImage?) -> Void) { nashiUnimplemented("UIImage.prepareThumbnail(of:completionHandler:)") }
    open func byPreparingThumbnail(ofSize size: CGSize) async -> UIImage? { nashiUnimplemented("UIImage.byPreparingThumbnail(ofSize:)") }
    open func withConfiguration(_ configuration: Configuration) -> UIImage { nashiUnimplemented("UIImage.withConfiguration(_:)") }
    open func applyingSymbolConfiguration(_ configuration: SymbolConfiguration) -> UIImage? { nashiUnimplemented("UIImage.applyingSymbolConfiguration(_:)") }
    open func imageFlippedForRightToLeftLayoutDirection() -> UIImage { nashiUnimplemented("UIImage.imageFlippedForRightToLeftLayoutDirection()") }
    open func imageWithoutBaseline() -> UIImage { nashiUnimplemented("UIImage.imageWithoutBaseline()") }
    open func withBaselineOffset(fromBottom baselineOffset: CGFloat) -> UIImage { nashiUnimplemented("UIImage.withBaselineOffset(fromBottom:)") }
    open class var add: UIImage { nashiUnimplemented("UIImage.add") }
    open class var remove: UIImage { nashiUnimplemented("UIImage.remove") }
    open class var actions: UIImage { nashiUnimplemented("UIImage.actions") }
    open class var checkmark: UIImage { nashiUnimplemented("UIImage.checkmark") }
    open class var strokedCheckmark: UIImage { nashiUnimplemented("UIImage.strokedCheckmark") }
    open var configuration: Configuration? { nashiUnimplemented("UIImage.configuration") }
    open var symbolConfiguration: SymbolConfiguration? { nashiUnimplemented("UIImage.symbolConfiguration") }
    open var traitCollection: UITraitCollection { nashiUnimplemented("UIImage.traitCollection") }
    open func imageRestrictedToStandardDynamicRange() -> UIImage { nashiUnimplemented("UIImage.imageRestrictedToStandardDynamicRange()") }
    public func heicData() -> Data? { nashiUnimplemented("UIImage.heicData()") }
    open func stretchableImage(withLeftCapWidth leftCapWidth: Int, topCapHeight: Int) -> UIImage { nashiUnimplemented("UIImage.stretchableImage(withLeftCapWidth:topCapHeight:)") }
    open var leftCapWidth: Int { nashiUnimplemented("UIImage.leftCapWidth") }
    open var topCapHeight: Int { nashiUnimplemented("UIImage.topCapHeight") }

    private let backing: CGImage?
    private let storedScale: CGFloat
    private let orientation: Orientation
    private let mode: RenderingMode
    private let alignment: UIEdgeInsets
    private let storedCaps: UIEdgeInsets
    private let storedResizingMode: ResizingMode

    public override init() {
        backing = nil
        storedScale = 1
        orientation = .up
        mode = .automatic
        alignment = .zero
        storedCaps = .zero
        storedResizingMode = .tile
        super.init()
    }

    public init(cgImage: CGImage) {
        backing = cgImage
        storedScale = 1
        orientation = .up
        mode = .automatic
        alignment = .zero
        storedCaps = .zero
        storedResizingMode = .tile
        super.init()
    }

    public init(cgImage: CGImage, scale: CGFloat, orientation: Orientation) {
        backing = cgImage
        storedScale = scale <= 0 ? 1 : scale
        self.orientation = orientation
        mode = .automatic
        alignment = .zero
        storedCaps = .zero
        storedResizingMode = .tile
        super.init()
    }

    private init(backing: CGImage?, scale: CGFloat, orientation: Orientation, mode: RenderingMode, alignment: UIEdgeInsets, caps: UIEdgeInsets, resizingMode: ResizingMode) {
        self.backing = backing
        storedScale = scale
        self.orientation = orientation
        self.mode = mode
        self.alignment = alignment
        storedCaps = caps
        storedResizingMode = resizingMode
        super.init()
    }

    public init?(data: Data) {
        guard let decoded = UIImage.decode(data) else { return nil }
        backing = decoded.image
        storedScale = 1
        orientation = decoded.orientation
        mode = .automatic
        alignment = .zero
        storedCaps = .zero
        storedResizingMode = .tile
        super.init()
    }

    public init?(data: Data, scale: CGFloat) {
        guard let decoded = UIImage.decode(data) else { return nil }
        backing = decoded.image
        storedScale = scale <= 0 ? 1 : scale
        orientation = decoded.orientation
        mode = .automatic
        alignment = .zero
        storedCaps = .zero
        storedResizingMode = .tile
        super.init()
    }

    private static func decode(_ data: Data) -> (image: CGImage, orientation: Orientation)? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) ?? nashiImageSourceCreatePartialJPEG(source) else { return nil }
        let orientation: Orientation
        switch nashiImageSourceOrientation(source) {
        case 2: orientation = .upMirrored
        case 3: orientation = .down
        case 4: orientation = .downMirrored
        case 5: orientation = .leftMirrored
        case 6: orientation = .right
        case 7: orientation = .rightMirrored
        case 8: orientation = .left
        default: orientation = .up
        }
        return (image, orientation)
    }

    open var cgImage: CGImage? { backing }
    open var scale: CGFloat { storedScale }
    open var imageOrientation: Orientation { orientation }
    open var size: CGSize {
        guard let backing else { return .zero }
        let w = CGFloat(backing.width) / storedScale
        let h = CGFloat(backing.height) / storedScale
        switch orientation {
        case .left, .right, .leftMirrored, .rightMirrored: return CGSize(width: h, height: w)
        default: return CGSize(width: w, height: h)
        }
    }

    open var renderingMode: RenderingMode { mode }
    open var capInsets: UIEdgeInsets { storedCaps }
    open var resizingMode: ResizingMode { storedResizingMode }
    open var alignmentRectInsets: UIEdgeInsets { alignment }
    // docs/spec/UIKit/UIImage.md, D29 and U10: supported bitmap images have no animations.
    open var images: [UIImage]? { nil }
    // docs/spec/UIKit/UIImage.md, D29 and U10.
    open var duration: TimeInterval { 0 }
    // docs/spec/UIKit/UIImage.md, D29 and U10: bitmap rather than symbol backing.
    open var isSymbolImage: Bool { false }
    // docs/spec/UIKit/UIImage.md, U2 and U10.
    open var flipsForRightToLeftLayoutDirection: Bool { false }
    // docs/spec/UIKit/UIImage.md, U10.
    open var baselineOffsetFromBottom: CGFloat? { nil }
    // docs/spec/UIKit/UIImage.md, U10: ordinary bitmap backing.
    open var isHighDynamicRange: Bool { false }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIImage else { return false }
        return self === other || (backing === other.backing && storedScale == other.storedScale && orientation == other.orientation && mode == other.mode && alignment == other.alignment && storedCaps == other.storedCaps && storedResizingMode == other.storedResizingMode)
    }

    open override var hash: Int { backing.map { ObjectIdentifier($0).hashValue } ?? 0 }

    open var imageRendererFormat: UIGraphicsImageRendererFormat {
        let opaque: Bool
        switch backing?.alphaInfo {
        case .some(.none), .some(.noneSkipFirst), .some(.noneSkipLast): opaque = backing?.isMask == false
        default: opaque = false
        }
        return UIGraphicsImageRendererFormat(imageScale: storedScale, opaque: opaque)
    }
    open func withRenderingMode(_ renderingMode: RenderingMode) -> UIImage {
        if mode == renderingMode { return self }
        return UIImage(backing: backing, scale: storedScale, orientation: orientation, mode: renderingMode, alignment: alignment, caps: storedCaps, resizingMode: storedResizingMode)
    }
    open func withTintColor(_ color: UIColor) -> UIImage { nashiUnimplemented("UIImage.withTintColor(_:)") }
    open func withTintColor(_ color: UIColor, renderingMode: RenderingMode) -> UIImage { nashiUnimplemented("UIImage.withTintColor(_:renderingMode:)") }
    open func resizableImage(withCapInsets capInsets: UIEdgeInsets) -> UIImage { resizableImage(withCapInsets: capInsets, resizingMode: .tile) }
    open func resizableImage(withCapInsets capInsets: UIEdgeInsets, resizingMode: ResizingMode) -> UIImage {
        UIImage(backing: backing, scale: storedScale, orientation: orientation, mode: mode,
                alignment: alignment, caps: capInsets, resizingMode: resizingMode)
    }
    open func withAlignmentRectInsets(_ alignmentInsets: UIEdgeInsets) -> UIImage {
        UIImage(backing: backing, scale: storedScale, orientation: orientation, mode: mode, alignment: alignmentInsets, caps: storedCaps, resizingMode: storedResizingMode)
    }
    open func withHorizontallyFlippedOrientation() -> UIImage {
        let flipped = Orientation(rawValue: orientation.rawValue ^ 4)!
        return UIImage(backing: backing, scale: storedScale, orientation: flipped, mode: mode, alignment: alignment, caps: storedCaps, resizingMode: storedResizingMode)
    }
    open func draw(at point: CGPoint) { nashiUnimplemented("UIImage.draw(at:)") }
    open func draw(at point: CGPoint, blendMode: CGBlendMode, alpha: CGFloat) { nashiUnimplemented("UIImage.draw(at:blendMode:alpha:)") }
    open func draw(in rect: CGRect) { nashiUnimplemented("UIImage.draw(in:)") }
    open func draw(in rect: CGRect, blendMode: CGBlendMode, alpha: CGFloat) { nashiUnimplemented("UIImage.draw(in:blendMode:alpha:)") }
    open func drawAsPattern(in rect: CGRect) { nashiUnimplemented("UIImage.drawAsPattern(in:)") }
    public func pngData() -> Data? { nashiUnimplemented("UIImage.pngData()") }
    public func jpegData(compressionQuality: CGFloat) -> Data? { nashiUnimplemented("UIImage.jpegData(compressionQuality:)") }
}

public struct UIImageReader {}
