// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics
import NashiUIKitTypes
import ImageIO
internal import NashiRuntime

// docs/spec/UIKit/UIImage.md, D1–D10 and U1–U10, U50–U52.
@objc(UIImage)
open class UIImage: NSObject, @unchecked Sendable {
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

    private let backing: CGImage?
    private let storedScale: CGFloat
    private let orientation: Orientation
    private let mode: RenderingMode
    private let alignment: UIEdgeInsets

    public override init() {
        backing = nil
        storedScale = 1
        orientation = .up
        mode = .automatic
        alignment = .zero
        super.init()
    }

    public convenience init(cgImage: CGImage) {
        self.init(cgImage: cgImage, scale: 1, orientation: .up)
    }

    public init(cgImage: CGImage, scale: CGFloat, orientation: Orientation) {
        backing = cgImage
        storedScale = scale <= 0 ? 1 : scale
        self.orientation = orientation
        mode = .automatic
        alignment = .zero
        super.init()
    }

    private init(backing: CGImage?, scale: CGFloat, orientation: Orientation, mode: RenderingMode, alignment: UIEdgeInsets) {
        self.backing = backing
        storedScale = scale
        self.orientation = orientation
        self.mode = mode
        self.alignment = alignment
        super.init()
    }

    public convenience init?(data: Data) {
        self.init(data: data, scale: 1)
    }

    public convenience init?(data: Data, scale: CGFloat) {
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
        self.init(cgImage: image, scale: scale, orientation: orientation)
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
    open var capInsets: UIEdgeInsets { .zero }
    open var resizingMode: ResizingMode { .tile }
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
        return self === other || (backing === other.backing && storedScale == other.storedScale && orientation == other.orientation && mode == other.mode && alignment == other.alignment)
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
        return UIImage(backing: backing, scale: storedScale, orientation: orientation, mode: renderingMode, alignment: alignment)
    }
    open func withTintColor(_ color: UIColor) -> UIImage { nashiUnimplemented("UIImage.withTintColor(_:)") }
    open func withTintColor(_ color: UIColor, renderingMode: RenderingMode) -> UIImage { nashiUnimplemented("UIImage.withTintColor(_:renderingMode:)") }
    open func resizableImage(withCapInsets capInsets: UIEdgeInsets) -> UIImage { nashiUnimplemented("UIImage.resizableImage(withCapInsets:)") }
    open func resizableImage(withCapInsets capInsets: UIEdgeInsets, resizingMode: ResizingMode) -> UIImage { nashiUnimplemented("UIImage.resizableImage(withCapInsets:resizingMode:)") }
    open func withAlignmentRectInsets(_ alignmentInsets: UIEdgeInsets) -> UIImage {
        UIImage(backing: backing, scale: storedScale, orientation: orientation, mode: mode, alignment: alignmentInsets)
    }
    open func withHorizontallyFlippedOrientation() -> UIImage {
        let flipped = Orientation(rawValue: orientation.rawValue ^ 4)!
        return UIImage(backing: backing, scale: storedScale, orientation: flipped, mode: mode, alignment: alignment)
    }
    open func draw(at point: CGPoint) { nashiUnimplemented("UIImage.draw(at:)") }
    open func draw(at point: CGPoint, blendMode: CGBlendMode, alpha: CGFloat) { nashiUnimplemented("UIImage.draw(at:blendMode:alpha:)") }
    open func draw(in rect: CGRect) { nashiUnimplemented("UIImage.draw(in:)") }
    open func draw(in rect: CGRect, blendMode: CGBlendMode, alpha: CGFloat) { nashiUnimplemented("UIImage.draw(in:blendMode:alpha:)") }
    open func drawAsPattern(in rect: CGRect) { nashiUnimplemented("UIImage.drawAsPattern(in:)") }
    public func pngData() -> Data? { nashiUnimplemented("UIImage.pngData()") }
    public func jpegData(compressionQuality: CGFloat) -> Data? { nashiUnimplemented("UIImage.jpegData(compressionQuality:)") }
}
