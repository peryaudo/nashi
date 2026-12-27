// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics
import NashiUIKitTypes
import ImageIO
internal import NashiRuntime

// docs/spec/UIKit/UIImage.md, D1–D10 and U1–U10, U50–U52.
@objc(UIImage)
open class UIImage: NSObject, NSSecureCoding, NSItemProviderReading, NSItemProviderWriting, @unchecked Sendable {
    // Configuration, SymbolConfiguration and their value types are in UIImageSymbolConfiguration.swift.
    // The raw values are the oracle's (docs/spec/UIKit/UITraitCollection.md, U12).
    @frozen public struct DynamicRange: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public static let unspecified = Self(rawValue: -1)!
        public static let standard = Self(rawValue: 0)!
        public static let constrainedHigh = Self(rawValue: 1)!
        public static let high = Self(rawValue: 2)!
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
    // UIImage.md, "Images of the app's bundle".
    public convenience init?(named name: String) {
        guard let image = NamedImages.image(name, in: nil, traits: nil) else { return nil }
        self.init(answering: image)
    }
    public convenience init?(named name: String, in bundle: Bundle?, compatibleWith traitCollection: UITraitCollection?) {
        guard let image = NamedImages.image(name, in: bundle, traits: traitCollection) else { return nil }
        self.init(answering: image)
    }
    public convenience init?(named name: String, in bundle: Bundle?, with configuration: Configuration?) {
        guard configuration == nil else { nashiUnimplemented("UIImage.init(named:in:with:)") }
        guard let image = NamedImages.image(name, in: bundle, traits: nil) else { return nil }
        self.init(answering: image)
    }
    public required convenience init(imageLiteralResourceName name: String) {
        guard let image = NamedImages.image(name, in: nil, traits: nil) else {
            preconditionFailure("UIImage(imageLiteralResourceName:): the app's bundle has no image \(name)")
        }
        self.init(answering: image)
    }
    public convenience init?(named name: String, in bundle: Bundle? = nil, variableValue: Double, configuration: Configuration? = nil) { nashiUnimplemented("UIImage.init(named:in:variableValue:configuration:)") }
    public convenience init?(systemName name: String) {
        guard let image = UIImage.symbol(name, configuration: nil) else { return nil }
        self.init(answering: image)
    }
    public convenience init?(systemName name: String, compatibleWith traitCollection: UITraitCollection?) {
        let configuration = Configuration(traitCollection: traitCollection)
        guard let image = UIImage.symbol(name, configuration: configuration) else { return nil }
        self.init(answering: image)
    }
    public convenience init?(systemName name: String, withConfiguration configuration: Configuration?) {
        guard let image = UIImage.symbol(name, configuration: configuration) else { return nil }
        self.init(answering: image)
    }
    public convenience init?(systemName name: String, variableValue: Double, configuration: Configuration? = nil) { nashiUnimplemented("UIImage.init(systemName:variableValue:configuration:)") }
    // UIImage.md, "Files".
    public init?(contentsOfFile path: String) {
        guard let file = UIImage.readFile(at: path), let decoded = UIImage.decode(file.data) else { return nil }
        backing = decoded.image
        storedScale = file.scale
        orientation = decoded.orientation
        mode = .automatic
        alignment = .zero
        storedCaps = .zero
        storedResizingMode = .tile
        super.init()
    }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIImage.init(coder:)") }
    open class var supportsSecureCoding: Bool { nashiUnimplemented("UIImage.supportsSecureCoding") }
    open func encode(with coder: NSCoder) { nashiUnimplemented("UIImage.encode(with:)") }
    open class var readableTypeIdentifiersForItemProvider: [String] { nashiUnimplemented("UIImage.readableTypeIdentifiersForItemProvider") }
    open class var writableTypeIdentifiersForItemProvider: [String] { nashiUnimplemented("UIImage.writableTypeIdentifiersForItemProvider") }
    open class func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self { nashiUnimplemented("UIImage.object(withItemProviderData:typeIdentifier:)") }
    open func loadData(withTypeIdentifier typeIdentifier: String, forItemProviderCompletionHandler completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress? { nashiUnimplemented("UIImage.loadData(withTypeIdentifier:forItemProviderCompletionHandler:)") }
    open class func animatedImageNamed(_ name: String, duration: TimeInterval) -> UIImage? { nashiUnimplemented("UIImage.animatedImageNamed(_:duration:)") }
    open class func animatedImage(with images: [UIImage], duration: TimeInterval) -> UIImage? {
        guard let first = images.first else { return nil }
        guard first.frames == nil, first.symbolName == nil else { nashiUnimplemented("UIImage.animatedImage(with:duration:)") }
        let image = UIImage(backing: first.backing, scale: first.storedScale, orientation: first.orientation, mode: first.mode, alignment: first.alignment, caps: first.storedCaps, resizingMode: first.storedResizingMode)
        image.nashiTint = first.nashiTint
        image.frames = images
        // UIImageView.md Q37: a duration of zero stands for 1/30 of a second per image.
        image.frameDuration = duration > 0 ? duration : TimeInterval(images.count) / 30
        return image
    }
    open class func animatedResizableImageNamed(_ name: String, capInsets: UIEdgeInsets, duration: TimeInterval) -> UIImage? { nashiUnimplemented("UIImage.animatedResizableImageNamed(_:capInsets:duration:)") }
    open class func animatedResizableImageNamed(_ name: String, capInsets: UIEdgeInsets, resizingMode: ResizingMode, duration: TimeInterval) -> UIImage? { nashiUnimplemented("UIImage.animatedResizableImageNamed(_:capInsets:resizingMode:duration:)") }
    // UIImage.md, "Preparation and thumbnails".
    open func preparingForDisplay() -> UIImage? {
        guard symbolName == nil else { nashiUnimplemented("UIImage.preparingForDisplay() of a symbol") }
        return backing == nil ? nil
            : adapting(derived("UIImage.preparingForDisplay()")) { $0.preparingForDisplay() ?? $0 }
    }
    open func prepareForDisplay(completionHandler: @escaping @Sendable (UIImage?) -> Void) {
        DispatchQueue.global().async { completionHandler(self.preparingForDisplay()) }
    }
    open func byPreparingForDisplay() async -> UIImage? { preparingForDisplay() }
    open func preparingThumbnail(of size: CGSize) -> UIImage? {
        // A symbol has no bitmap and so no thumbnail.
        guard let backing else { return nil }
        // What a thumbnail keeps of an animation has not been observed.
        guard frames == nil else { nashiUnimplemented("UIImage.preparingThumbnail(of:)") }
        // UIImage.md, "Thumbnails": the longer side of the request bounds the longer stored side.
        let longest = (max(size.width, size.height) * storedScale).rounded(.up)
        guard size.width >= 0, size.height >= 0, size.width.isFinite, size.height.isFinite,
              longest.isFinite, longest > 0 else { return nil }
        // Core Graphics here draws into no wider bitmap.
        guard longest <= 16_384 else { nashiUnimplemented("UIImage.preparingThumbnail(of:)") }
        let side = Int(longest), long = max(backing.width, backing.height)
        let width = max(1, side * backing.width / long), height = max(1, side * backing.height / long)
        let alpha: CGImageAlphaInfo = isOpaqueBacking ? .noneSkipLast : .premultipliedLast
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: space, bitmapInfo: alpha.rawValue) else { return nil }
        context.draw(backing, in: CGRect(x: 0, y: 0, width: width, height: height))
        guard let bitmap = context.makeImage() else { return nil }
        let image = UIImage(backing: bitmap, scale: storedScale, orientation: orientation, mode: mode,
                            alignment: .zero, caps: .zero, resizingMode: .tile)
        image.nashiTint = nashiTint
        image.flips = flips
        return adapting(image) { $0.preparingThumbnail(of: size) ?? $0 }
    }
    open func prepareThumbnail(of size: CGSize, completionHandler: @escaping @Sendable (UIImage?) -> Void) {
        DispatchQueue.global().async { completionHandler(self.preparingThumbnail(of: size)) }
    }
    open func byPreparingThumbnail(ofSize size: CGSize) async -> UIImage? { preparingThumbnail(of: size) }
    // D12: replaces the image's configuration.
    open func withConfiguration(_ configuration: Configuration) -> UIImage {
        guard symbolName != nil else { return configured(configuration) }
        return reconfigured(SymbolConfiguration.nashiImageConfiguration(configuration))
    }
    // D12: applies on top of it.
    open func applyingSymbolConfiguration(_ configuration: SymbolConfiguration) -> UIImage? {
        guard symbolName != nil, let current = symbolConfiguration else {
            return configured(storedConfiguration?.applying(configuration) ?? configuration)
        }
        let applied = current.applying(configuration)
        return applied === current ? self : reconfigured(applied)
    }
    open func imageFlippedForRightToLeftLayoutDirection() -> UIImage {
        let image = derived("UIImage.imageFlippedForRightToLeftLayoutDirection()")
        image.flips = true
        return adapting(image) { $0.imageFlippedForRightToLeftLayoutDirection() }
    }
    open func imageWithoutBaseline() -> UIImage {
        let image = derived("UIImage.imageWithoutBaseline()")
        image.baselineOverride = .some(nil)
        return adapting(image) { $0.imageWithoutBaseline() }
    }
    open func withBaselineOffset(fromBottom baselineOffset: CGFloat) -> UIImage {
        let image = derived("UIImage.withBaselineOffset(fromBottom:)")
        image.baselineOverride = .some(baselineOffset)
        return adapting(image) { $0.withBaselineOffset(fromBottom: baselineOffset) }
    }
    open class var add: UIImage { nashiUnimplemented("UIImage.add") }
    open class var remove: UIImage { nashiUnimplemented("UIImage.remove") }
    open class var actions: UIImage { nashiUnimplemented("UIImage.actions") }
    open class var checkmark: UIImage { nashiUnimplemented("UIImage.checkmark") }
    open class var strokedCheckmark: UIImage { nashiUnimplemented("UIImage.strokedCheckmark") }
    // D11.
    open var configuration: Configuration? { storedConfiguration ?? Configuration(traitCollection: nil) }
    open var symbolConfiguration: SymbolConfiguration? {
        symbolName == nil ? nil : storedConfiguration as? SymbolConfiguration
    }
    open var traitCollection: UITraitCollection { nashiUnimplemented("UIImage.traitCollection") }
    // docs/spec/UIKit/UIImage.md, "Image assets and identification": every image has an asset, its
    // own until it is registered in another.
    open var imageAsset: UIImageAsset? {
        assetLock.withLock {
            if let storedAsset { return storedAsset }
            let own = UIImageAsset(ownedByImage: ())
            storedAsset = own
            return own
        }
    }
    // No copy takes the identifier.
    @MainActor open var accessibilityIdentifier: String? {
        get { writtenIdentifier }
        set { writtenIdentifier = newValue }
    }
    @MainActor open var preferredPresentationSizeForItemProvider: CGSize { size }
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
    // UIImageView.md Q28: a tinted image keeps its backing and is tinted when drawn.
    package private(set) var nashiTint: UIColor?
    // UIImage.md U36: zero insets tile an image made resizable, not a plain one.
    private(set) var nashiResizable = false
    // UIImageView.md Q37: an animated image keeps its frames and shows the first.
    private var frames: [UIImage]?
    private var frameDuration: TimeInterval = 0
    private var flips = false
    private var writtenIdentifier: String?
    private let assetLock = NSLock()
    private var storedAsset: UIImageAsset?
    // A symbol image has a name, a symbol configuration and no backing.
    private var symbolName: String?
    private var storedConfiguration: Configuration?
    private var alignsAsGiven = false
    private var baselineOverride: CGFloat??
    private let renderLock = NSLock()
    /// The color a symbol was first drawn in, which drawing it again keeps.
    private var renderedColor: CGColor?
    /// Where a symbol's bitmap differs from the image's own: its size and where the image's points lie in it.
    private var placement: SymbolPlacement?
    private var placedCopy: UIImage?
    /// Set on a catalog image whose other appearance uses another file, with that image.
    internal var followsAppearance = false
    internal var counterpart: (isDark: Bool, make: () -> UIImage?)?

    /// A symbol image whose bitmap is `canvas` points large and shows the image's point (x, y) at
    /// `placed` of it, for a frame that the image is stretched over: the icon is drawn at the frame's own
    /// pixels, so that stretching does not soften its edges. Itself for any other image and for a canvas or
    /// scale that is not finite and positive.
    package func nashiSymbol(canvas: CGSize, placed: CGAffineTransform) -> UIImage {
        let lengths = [canvas.width, canvas.height, placed.a, placed.d]
        guard symbolName != nil, lengths.allSatisfy({ $0 > 0 && $0.isFinite }), placed.tx.isFinite,
              placed.ty.isFinite else { return self }
        let wanted = SymbolPlacement(canvas: canvas, placed: placed)
        if let made = placedCopy, made.placement == wanted { return made }
        let copy = derived("Image.resizable()")
        copy.placement = wanted
        placedCopy = copy
        return copy
    }

    /// A copy that belongs to no asset, and then the copy `asset` answers with.
    func assetCopy(of asset: UIImageAsset? = nil) -> UIImage {
        let copy = derived("UIImageAsset.register(_:with:)")
        copy.storedAsset = asset
        return copy
    }

    func register(in asset: UIImageAsset) {
        assetLock.withLock { storedAsset = asset }
    }

    private var registeringAsset: UIImageAsset? { assetLock.withLock { storedAsset } }

    /// Whether an appearance can change what is shown.
    var hasVariants: Bool { counterpart != nil || registeringAsset?.variant(dark: true) != nil }

    /// Whether a plain drawing trial can be reused without invoking an image provider.
    package var nashiHasFixedDrawSource: Bool {
        type(of: self) == UIImage.self && registeringAsset == nil && counterpart == nil &&
            symbolName == nil && nashiTint == nil && mode != .alwaysTemplate &&
            frames == nil && storedCaps == .zero && !(nashiResizable && storedResizingMode == .tile) &&
            backing?.nashiHasFixedDrawSource == true
    }

    /// The variant of the image for an appearance; the image itself where it has only one.
    package func nashiVariant(dark: Bool) -> UIImage {
        if let registered = registeringAsset?.variant(dark: dark) { return registered }
        guard let counterpart, counterpart.isDark != dark else { return self }
        return counterpart.make() ?? self
    }

    // A copy of an image with variants has the same copy as its other variant.
    private func adapting(_ copy: UIImage, _ same: @escaping (UIImage) -> UIImage) -> UIImage {
        if let counterpart {
            copy.counterpart = (counterpart.isDark, { counterpart.make().map(same) })
        }
        return copy
    }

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

    private static func symbol(_ name: String, configuration: Configuration?) -> UIImage? {
        // A symbol without a recorded size or without an icon is one still: what needs either traps.
        switch SymbolRecordings.answered(name) ?? (SystemIconTable.icon(for: name) != nil ? true : nil) {
        case false: return nil
        case true: return cachedSymbol(name, SymbolConfiguration.nashiImageConfiguration(configuration))
        default:
            // A lookup is exact: a name that differs from a symbol's in case or outer space has none.
            let plain = name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if name.isEmpty || (plain != name && (SymbolRecordings.answered(plain) == true || SystemIconTable.icon(for: plain) != nil)) { return nil }
            nashiUnimplemented("UIImage(systemName:) of \(name), a name no recording knows")
        }
    }

    private static func cachedSymbol(_ name: String, _ configuration: SymbolConfiguration) -> UIImage {
        let traits = configuration.traitCollection
        let key = SymbolImageCache.Key(name: name, values: configuration.symbolValues,
                                       traits: traits,
                                       locale: configuration.locale?.identifier)
        return SymbolImageCache.shared.image(key) {
            // The screen's scale.
            let image = UIImage(backing: nil, scale: 3, orientation: .up, mode: .automatic, alignment: .zero,
                                caps: .zero, resizingMode: .tile)
            image.symbolName = name
            image.storedConfiguration = configuration
            return image
        }
    }

    /// This symbol under another configuration: the lookup's own image where nothing else was changed.
    private func reconfigured(_ configuration: SymbolConfiguration) -> UIImage {
        guard let symbolName else { return self }
        let plain = UIImage.cachedSymbol(symbolName, configuration)
        if mode == .automatic && nashiTint == nil && !flips && !alignsAsGiven && baselineOverride == nil
            && !nashiResizable && orientation == .up {
            return plain
        }
        return configured(configuration)
    }

    private func configured(_ configuration: Configuration) -> UIImage {
        let image = derived("UIImage.withConfiguration(_:)")
        image.storedConfiguration = configuration
        image.frames = frames
        image.frameDuration = frameDuration
        return adapting(image) { $0.configured(configuration) }
    }

    /// The symbol image a view shows under its preferred configuration: what the image itself
    /// sets wins, value by value.
    func nashiPreferring(_ preferred: SymbolConfiguration?) -> UIImage {
        guard let preferred, let current = symbolConfiguration else { return self }
        let merged = preferred.applying(current)
        return merged.symbolValues == current.symbolValues ? self : reconfigured(merged)
    }

    private var symbolMetrics: SymbolMetrics? {
        guard let symbolName, let configuration = symbolConfiguration else { return nil }
        return SymbolMetrics.of(symbolName, configuration.symbolValues, traits: configuration.traitCollection)
    }

    private var symbolColor: UIColor? { symbolConfiguration?.symbolValues.color?.colors.first }

    /// Whether the image takes the color of where it is drawn (D13).
    package var nashiIsTemplate: Bool {
        guard symbolName != nil else { return mode == .alwaysTemplate }
        if mode == .alwaysOriginal || symbolColor != nil { return false }
        return mode == .alwaysTemplate || nashiTint == nil
    }

    // The icon for the name in the recorded size and box, in the first configured color or else black.
    private var symbolImage: CGImage? {
        guard let symbolName, let configuration = symbolConfiguration, let metrics = symbolMetrics else { return nil }
        renderLock.lock()
        defer { renderLock.unlock() }
        let asked = SymbolMetrics.asked(configuration.symbolValues, traits: configuration.traitCollection)
        let color = renderedColor ?? (symbolColor ?? UIColor.black).cgColor
        let own = SymbolPlacement(canvas: metrics.size, placed: .identity)
        let key = SymbolBitmaps.Key(name: symbolName, pointSize: asked.pointSize, weight: asked.weight,
                                    scale: asked.scale, color: color, screenScale: storedScale,
                                    placement: placement ?? own)
        let bitmap = SymbolBitmaps.shared.bitmap(key) {
            guard SystemIconTable.icon(for: symbolName) != nil else {
                nashiUnimplemented("UIImage.cgImage of \(symbolName), which SystemIconTable lacks")
            }
            guard let box = SymbolInk.box(of: symbolName, imageSize: metrics.size, pointSize: asked.pointSize,
                                          weight: asked.weight, scale: asked.scale) else {
                nashiUnimplemented("UIImage.cgImage of \(symbolName), which has no recorded box")
            }
            func drawn(_ placement: SymbolPlacement) -> CGImage? {
                SystemIcon.image(named: symbolName, weight: UIImage.SymbolWeight.fontWeights[asked.weight - 1],
                                 size: placement.canvas, fitting: box, color: color,
                                 scale: storedScale, placed: placement.placed)?.cgImage
            }
            // A bitmap beyond the largest side is left to the image's own, enlarged.
            return placement.flatMap(drawn) ?? drawn(own)
        }
        renderedColor = color
        return bitmap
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

    // The scale a file's name states, from its "@<n>x" suffix in either case.
    private static func statedScale(_ stem: String) -> CGFloat? {
        let name = stem.lowercased()
        return (1...4).first { name.hasSuffix("@\($0)x") }.map { CGFloat($0) }
    }

    // A name that states no scale stands for its variants too, the screen's
    // scale of 3 first. A path without an extension stands for a PNG file.
    private static func readFile(at path: String) -> (data: Data, scale: CGFloat)? {
        guard !path.isEmpty, !path.hasSuffix("/") else { return nil }
        let name = path as NSString
        let given = name.pathExtension
        let stem = given.isEmpty ? path : name.deletingPathExtension
        let suffix = given.isEmpty ? "png" : given
        var candidates: [(path: String, scale: CGFloat)]
        if let scale = statedScale(stem) {
            candidates = [("\(stem).\(suffix)", scale)]
        } else {
            candidates = [("\(stem)@3x.\(suffix)", 3), ("\(stem)@2x.\(suffix)", 2), ("\(stem).\(suffix)", 1)]
        }
        if given.isEmpty { candidates.append((path, statedScale(path) ?? 1)) }
        for candidate in candidates {
            if let data = NSData(contentsOfFile: candidate.path) { return (data as Data, candidate.scale) }
        }
        return nil
    }

    // docs/spec/UIKit/UIImage.md, "Images of the app's bundle".
    static func nashiNamedImage(data: Data, scale: CGFloat, mode: RenderingMode) -> UIImage? {
        guard let decoded = decode(data) else { return nil }
        return UIImage(backing: decoded.image, scale: scale, orientation: decoded.orientation, mode: mode,
                       alignment: .zero, caps: .zero, resizingMode: .tile)
    }

    private static func decode(_ data: Data) -> (image: CGImage, orientation: Orientation)? {
        let cost = NashiCostParts.begin(.imageDecode)
        defer { NashiCostParts.end(cost) }
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              // An image without pixels (ImageSource U65) is read as a partial JPEG too.
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil).flatMap({ $0.dataProvider?.nashiBytes == nil ? nil : $0 })
                ?? nashiImageSourceCreatePartialJPEG(source) else { return nil }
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

    open var cgImage: CGImage? { backing ?? symbolImage }
    open var scale: CGFloat { storedScale }
    open var imageOrientation: Orientation { orientation }
    open var size: CGSize {
        if let symbolMetrics { return symbolMetrics.size }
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
    open var alignmentRectInsets: UIEdgeInsets {
        alignsAsGiven ? alignment : symbolMetrics?.insets ?? alignment
    }
    // UIImage.md, D29 and U10; UIImageView.md Q37.
    open var images: [UIImage]? { frames }
    // UIImage.md, D29 and U10; UIImageView.md Q37.
    open var duration: TimeInterval { frameDuration }
    // docs/spec/UIKit/UIImage.md, D29 and U10: bitmap rather than symbol backing.
    open var isSymbolImage: Bool { symbolName != nil }
    // docs/spec/UIKit/UIImage.md, U2, U10 and D11.
    open var flipsForRightToLeftLayoutDirection: Bool { flips }
    // docs/spec/UIKit/UIImage.md, U10.
    open var baselineOffsetFromBottom: CGFloat? {
        if let baselineOverride { return baselineOverride }
        return symbolMetrics?.baseline
    }
    // docs/spec/UIKit/UIImage.md, U10: ordinary bitmap backing.
    open var isHighDynamicRange: Bool { false }

    // UIImage.md U51: cap insets and resizing mode do not take part, but a resizable image
    // is not equal to one that was never made resizable, asked from its side.
    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIImage, !nashiResizable || other.nashiResizable else { return false }
        return self === other || (symbolName == other.symbolName && storedConfiguration == other.storedConfiguration
            && alignsAsGiven == other.alignsAsGiven && baselineOverride == other.baselineOverride
            && (symbolName == nil || flips == other.flips) && backing === other.backing && storedScale == other.storedScale && orientation == other.orientation && mode == other.mode && alignment == other.alignment && nashiTint == other.nashiTint && frameDuration == other.frameDuration && frames == other.frames)
    }

    open override var hash: Int {
        guard let symbolName else { return backing.map { ObjectIdentifier($0).hashValue } ?? 0 }
        // Two names of one glyph hash alike: the same icon and the same recorded values.
        guard let icon = SystemIconTable.icon(for: symbolName), let recording = SymbolRecordings.shared.of(symbolName) else {
            return symbolName.hashValue
        }
        var hasher = Hasher()
        hasher.combine(icon.icon)
        hasher.combine(icon.filled)
        hasher.combine(recording.atBodyAndHundred)
        return hasher.finalize()
    }

    private func derived(_ member: String, orientation: Orientation? = nil, mode: RenderingMode? = nil,
                         alignment: UIEdgeInsets? = nil, caps: UIEdgeInsets? = nil,
                         resizingMode: ResizingMode? = nil) -> UIImage {
        // What a copy of an animated image keeps of its frames has not been observed.
        guard frames == nil else { nashiUnimplemented(member) }
        let image = UIImage(backing: backing, scale: storedScale, orientation: orientation ?? self.orientation,
                            mode: mode ?? self.mode, alignment: alignment ?? self.alignment,
                            caps: caps ?? storedCaps, resizingMode: resizingMode ?? storedResizingMode)
        image.nashiTint = nashiTint
        image.nashiResizable = nashiResizable
        image.flips = flips
        image.takeSymbol(from: self)
        if alignment != nil { image.alignsAsGiven = true }
        return image
    }

    private func takeSymbol(from other: UIImage) {
        symbolName = other.symbolName
        storedConfiguration = other.storedConfiguration
        alignsAsGiven = other.alignsAsGiven
        baselineOverride = other.baselineOverride
    }

    private var isOpaqueBacking: Bool {
        switch backing?.alphaInfo {
        case .some(.none), .some(.noneSkipFirst), .some(.noneSkipLast): return backing?.isMask == false
        default: return false
        }
    }

    open var imageRendererFormat: UIGraphicsImageRendererFormat {
        UIGraphicsImageRendererFormat(imageScale: storedScale, opaque: isOpaqueBacking)
    }
    open func withRenderingMode(_ renderingMode: RenderingMode) -> UIImage {
        if mode == renderingMode { return self }
        // UIImageView.md Q46: the copy of an animated image keeps its frames as they are.
        let image = UIImage(backing: backing, scale: storedScale, orientation: orientation, mode: renderingMode, alignment: alignment, caps: storedCaps, resizingMode: storedResizingMode)
        image.nashiTint = nashiTint
        image.nashiResizable = nashiResizable
        image.flips = flips
        image.frames = frames
        image.frameDuration = frameDuration
        image.takeSymbol(from: self)
        return adapting(image) { $0.withRenderingMode(renderingMode) }
    }
    // UIImage.md D15; UIImageView.md Q28.
    open func withTintColor(_ color: UIColor) -> UIImage {
        let image = derived("UIImage.withTintColor(_:)")
        image.nashiTint = color
        return adapting(image) { $0.withTintColor(color) }
    }
    open func withTintColor(_ color: UIColor, renderingMode: RenderingMode) -> UIImage {
        let image = derived("UIImage.withTintColor(_:renderingMode:)", mode: renderingMode)
        image.nashiTint = color
        return adapting(image) { $0.withTintColor(color, renderingMode: renderingMode) }
    }
    open func resizableImage(withCapInsets capInsets: UIEdgeInsets) -> UIImage { resizableImage(withCapInsets: capInsets, resizingMode: .tile) }
    open func resizableImage(withCapInsets capInsets: UIEdgeInsets, resizingMode: ResizingMode) -> UIImage {
        // UIImage.md U33, U53: tiling asked with zero insets keeps the source's mode.
        let image = derived("UIImage.resizableImage(withCapInsets:resizingMode:)", caps: capInsets,
                            resizingMode: capInsets == .zero && resizingMode == .tile ? storedResizingMode : resizingMode)
        image.nashiResizable = true
        return adapting(image) { $0.resizableImage(withCapInsets: capInsets, resizingMode: resizingMode) }
    }
    open func withAlignmentRectInsets(_ alignmentInsets: UIEdgeInsets) -> UIImage {
        adapting(derived("UIImage.withAlignmentRectInsets(_:)", alignment: alignmentInsets)) {
            $0.withAlignmentRectInsets(alignmentInsets)
        }
    }
    open func withHorizontallyFlippedOrientation() -> UIImage {
        let flipped = Orientation(rawValue: orientation.rawValue ^ 4)!
        return adapting(derived("UIImage.withHorizontallyFlippedOrientation()", orientation: flipped)) {
            $0.withHorizontallyFlippedOrientation()
        }
    }
    open func draw(at point: CGPoint) {
        nashiDraw(in: CGRect(origin: point, size: size), blendMode: .normal, alpha: 1)
    }
    open func draw(at point: CGPoint, blendMode: CGBlendMode, alpha: CGFloat) {
        nashiDraw(in: CGRect(origin: point, size: size), blendMode: blendMode, alpha: alpha)
    }
    open func draw(in rect: CGRect) { nashiDraw(in: rect, blendMode: .normal, alpha: 1) }
    open func draw(in rect: CGRect, blendMode: CGBlendMode, alpha: CGFloat) {
        nashiDraw(in: rect, blendMode: blendMode, alpha: alpha)
    }
    open func drawAsPattern(in rect: CGRect) { nashiDrawPattern(in: rect) }
    public func pngData() -> Data? {
        guard symbolName == nil else { nashiUnimplemented("UIImage.pngData() of a symbol") }
        guard let backing else { return nil }
        guard let data = nashiPNGData(backing, orientation: exifOrientation, scale: storedScale) else {
            nashiUnimplemented("UIImage.pngData()")
        }
        return data
    }
    public func jpegData(compressionQuality: CGFloat) -> Data? {
        guard symbolName == nil else { nashiUnimplemented("UIImage.jpegData(compressionQuality:) of a symbol") }
        guard let backing else { return nil }
        guard let data = nashiJPEGData(backing, quality: compressionQuality,
                                       orientation: exifOrientation, scale: storedScale) else {
            nashiUnimplemented("UIImage.jpegData(compressionQuality:)")
        }
        return data
    }
    // Indexed by `Orientation`'s raw value: the inverse of `decode`'s mapping.
    private var exifOrientation: Int { [1, 3, 8, 6, 2, 4, 5, 7][orientation.rawValue] }
}

public struct UIImageReader {}
