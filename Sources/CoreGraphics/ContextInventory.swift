// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/CoreGraphics/CGContext.md that no other file implements. Members that
// name an undeclared type are in docs/known-gaps/CoreGraphics/CGContext.md.
public import FoundationEssentials
internal import NashiRuntime

public typealias CGBitmapContextReleaseDataCallback = (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void

extension CGContext {
    public struct AuxiliaryInfo: Hashable, Sendable {
        public init() { nashiUnimplemented("CGContext.AuxiliaryInfo.init()") }
    }

    // Without a color space (an alpha-only bitmap) the initializer is not implemented.
    public convenience init?(data: UnsafeMutableRawPointer?, width: Int, height: Int,
                             bitsPerComponent: Int, bytesPerRow: Int, space: CGColorSpace?,
                             bitmapInfo: CGBitmapInfo) {
        guard let space else {
            nashiUnimplemented("CGContext.init(data:width:height:bitsPerComponent:bytesPerRow:space:bitmapInfo:)")
        }
        self.init(data: data, width: width, height: height, bitsPerComponent: bitsPerComponent,
                  bytesPerRow: bytesPerRow, space: space, bitmapInfo: bitmapInfo.rawValue)
    }
    public convenience init?(data: UnsafeMutableRawPointer?, width: Int, height: Int,
                             bitsPerComponent: Int, bytesPerRow: Int, space: CGColorSpace?,
                             bitmapInfo: CGBitmapInfo, releaseCallback: CGBitmapContextReleaseDataCallback?,
                             releaseInfo: UnsafeMutableRawPointer?) {
        nashiUnimplemented("CGContext.init(data:width:height:bitsPerComponent:bytesPerRow:space:bitmapInfo:releaseCallback:releaseInfo:)")
    }
    public convenience init?(data: UnsafeMutableRawPointer?, width: Int, height: Int,
                             bitsPerComponent: Int, bytesPerRow: Int, space: CGColorSpace,
                             bitmapInfo: UInt32, releaseCallback: CGBitmapContextReleaseDataCallback?,
                             releaseInfo: UnsafeMutableRawPointer?) {
        nashiUnimplemented("CGContext.init(data:width:height:bitsPerComponent:bytesPerRow:space:bitmapInfo:releaseCallback:releaseInfo:)")
    }
    public convenience init?(_ url: CFURL, mediaBox: UnsafePointer<CGRect>?, _ auxiliaryInfo: CFDictionary?) {
        nashiUnimplemented("CGContext.init(_:mediaBox:_:)")
    }

    // The number CFGetTypeID answers for it (docs/spec/CoreFoundation/Basics.md).
    public class var typeID: CFTypeID { UInt(bitPattern: ObjectIdentifier(CGContext.self)) }

    public func convertToDeviceSpace(_ point: CGPoint) -> CGPoint { nashiUnimplemented("CGContext.convertToDeviceSpace(_:)") }
    public func convertToDeviceSpace(_ rect: CGRect) -> CGRect { nashiUnimplemented("CGContext.convertToDeviceSpace(_:)") }
    public func convertToDeviceSpace(_ size: CGSize) -> CGSize { nashiUnimplemented("CGContext.convertToDeviceSpace(_:)") }
    public func convertToUserSpace(_ point: CGPoint) -> CGPoint { nashiUnimplemented("CGContext.convertToUserSpace(_:)") }
    public func convertToUserSpace(_ rect: CGRect) -> CGRect { nashiUnimplemented("CGContext.convertToUserSpace(_:)") }
    public func convertToUserSpace(_ size: CGSize) -> CGSize { nashiUnimplemented("CGContext.convertToUserSpace(_:)") }

    public func addLines(between points: [CGPoint]) { nashiUnimplemented("CGContext.addLines(between:)") }
    public func addRects(_ rects: [CGRect]) { nashiUnimplemented("CGContext.addRects(_:)") }
    public func addArc(tangent1End: CGPoint, tangent2End: CGPoint, radius: CGFloat) {
        nashiUnimplemented("CGContext.addArc(tangent1End:tangent2End:radius:)")
    }
    public func replacePathWithStrokedPath() { nashiUnimplemented("CGContext.replacePathWithStrokedPath()") }
    public var boundingBoxOfPath: CGRect { nashiUnimplemented("CGContext.boundingBoxOfPath") }
    public var currentPointOfPath: CGPoint { nashiUnimplemented("CGContext.currentPointOfPath") }
    public func pathContains(_ point: CGPoint, mode: CGPathDrawingMode) -> Bool {
        nashiUnimplemented("CGContext.pathContains(_:mode:)")
    }

    public func beginTransparencyLayer(in rect: CGRect, auxiliaryInfo: CFDictionary?) {
        nashiUnimplemented("CGContext.beginTransparencyLayer(in:auxiliaryInfo:)")
    }
    public func clip(to rect: CGRect, mask: CGImage) { nashiUnimplemented("CGContext.clip(to:mask:)") }

    public func setFillColor(_ components: UnsafePointer<CGFloat>) { nashiUnimplemented("CGContext.setFillColor(_:)") }
    public func setStrokeColor(_ components: UnsafePointer<CGFloat>) { nashiUnimplemented("CGContext.setStrokeColor(_:)") }
    public func setFillColor(cyan: CGFloat, magenta: CGFloat, yellow: CGFloat, black: CGFloat, alpha: CGFloat) {
        nashiUnimplemented("CGContext.setFillColor(cyan:magenta:yellow:black:alpha:)")
    }
    public func setStrokeColor(cyan: CGFloat, magenta: CGFloat, yellow: CGFloat, black: CGFloat, alpha: CGFloat) {
        nashiUnimplemented("CGContext.setStrokeColor(cyan:magenta:yellow:black:alpha:)")
    }
    public func setFillColorSpace(_ space: CGColorSpace) { nashiUnimplemented("CGContext.setFillColorSpace(_:)") }
    public func setStrokeColorSpace(_ space: CGColorSpace) { nashiUnimplemented("CGContext.setStrokeColorSpace(_:)") }
    public func setPatternPhase(_ phase: CGSize) { nashiUnimplemented("CGContext.setPatternPhase(_:)") }
    public func setShadow(offset: CGSize, blur: CGFloat) { nashiUnimplemented("CGContext.setShadow(offset:blur:)") }
    public func setShadow(offset: CGSize, blur: CGFloat, color: CGColor?) {
        nashiUnimplemented("CGContext.setShadow(offset:blur:color:)")
    }
    public func setFlatness(_ flatness: CGFloat) { nashiUnimplemented("CGContext.setFlatness(_:)") }
    public func setRenderingIntent(_ intent: CGColorRenderingIntent) { nashiUnimplemented("CGContext.setRenderingIntent(_:)") }
    public func setEDRTargetHeadroom(_ headroom: Float) -> Bool { nashiUnimplemented("CGContext.setEDRTargetHeadroom(_:)") }
    public func flush() { nashiUnimplemented("CGContext.flush()") }
    public func synchronize() { nashiUnimplemented("CGContext.synchronize()") }
    public func synchronizeAttributes() { nashiUnimplemented("CGContext.synchronizeAttributes()") }

    public var textMatrix: CGAffineTransform {
        get { nashiUnimplemented("CGContext.textMatrix") }
        set { nashiUnimplemented("CGContext.textMatrix") }
    }
    public var textPosition: CGPoint {
        get { nashiUnimplemented("CGContext.textPosition") }
        set { nashiUnimplemented("CGContext.textPosition") }
    }
    public func setCharacterSpacing(_ spacing: CGFloat) { nashiUnimplemented("CGContext.setCharacterSpacing(_:)") }
    public func setFontSize(_ size: CGFloat) { nashiUnimplemented("CGContext.setFontSize(_:)") }
    public func setAllowsFontSmoothing(_ allowsFontSmoothing: Bool) {
        nashiUnimplemented("CGContext.setAllowsFontSmoothing(_:)")
    }
    public func setAllowsFontSubpixelPositioning(_ allowsFontSubpixelPositioning: Bool) {
        nashiUnimplemented("CGContext.setAllowsFontSubpixelPositioning(_:)")
    }
    public func setAllowsFontSubpixelQuantization(_ allowsFontSubpixelQuantization: Bool) {
        nashiUnimplemented("CGContext.setAllowsFontSubpixelQuantization(_:)")
    }
    public func setShouldSmoothFonts(_ shouldSmoothFonts: Bool) { nashiUnimplemented("CGContext.setShouldSmoothFonts(_:)") }
    public func setShouldSubpixelPositionFonts(_ shouldSubpixelPositionFonts: Bool) {
        nashiUnimplemented("CGContext.setShouldSubpixelPositionFonts(_:)")
    }
    public func setShouldSubpixelQuantizeFonts(_ shouldSubpixelQuantizeFonts: Bool) {
        nashiUnimplemented("CGContext.setShouldSubpixelQuantizeFonts(_:)")
    }

    public func beginPDFPage(_ pageInfo: CFDictionary?) { nashiUnimplemented("CGContext.beginPDFPage(_:)") }
    public func endPDFPage() { nashiUnimplemented("CGContext.endPDFPage()") }
    public func beginPage(mediaBox: UnsafePointer<CGRect>?) { nashiUnimplemented("CGContext.beginPage(mediaBox:)") }
    public func endPage() { nashiUnimplemented("CGContext.endPage()") }
    public func closePDF() { nashiUnimplemented("CGContext.closePDF()") }
    public func addDestination(_ name: CFString, at point: CGPoint) { nashiUnimplemented("CGContext.addDestination(_:at:)") }
    public func setDestination(_ name: CFString, for rect: CGRect) { nashiUnimplemented("CGContext.setDestination(_:for:)") }
    public func setURL(_ url: CFURL, for rect: CGRect) { nashiUnimplemented("CGContext.setURL(_:for:)") }
    public func addDocumentMetadata(_ metadata: CFData?) { nashiUnimplemented("CGContext.addDocumentMetadata(_:)") }
}
