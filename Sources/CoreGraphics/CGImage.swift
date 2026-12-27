// SPDX-License-Identifier: Apache-2.0
internal import FoundationEssentials
internal import NashiRuntime

// Image metadata, validation and identity follow the CGImage memo U4–U18.
public final class CGImage: Hashable, @unchecked Sendable {
    public let width: Int
    public let height: Int
    public let bitsPerComponent: Int
    public let bitsPerPixel: Int
    public let bytesPerRow: Int
    public let colorSpace: CGColorSpace?
    public let bitmapInfo: CGBitmapInfo
    public let dataProvider: CGDataProvider?
    public let shouldInterpolate: Bool
    public let renderingIntent: CGColorRenderingIntent
    /// The bytes used by a draw cannot change or invoke a data-provider callback.
    package var nashiHasFixedDrawSource: Bool {
        (croppedBits?.provider ?? dataProvider)?.hasFixedBytes == true && maskState == nil && decode == nil
    }
    public var isMask: Bool { colorSpace == nil }
    public var alphaInfo: CGImageAlphaInfo { CGImageAlphaInfo(rawValue: bitmapInfo.rawValue & 31)! }
    public var byteOrderInfo: CGImageByteOrderInfo { CGImageByteOrderInfo(rawValue: bitmapInfo.rawValue & 28672)! }
    public var pixelFormatInfo: CGImagePixelFormatInfo { CGImagePixelFormatInfo(rawValue: bitmapInfo.rawValue & 983040)! }
    public let utType: CFString?
    // A crop that starts inside a byte has repacked provider bytes, but draws
    // the source's bits (ImageDrawing U23). Offsets are in bits.
    var maskState: ImageMaskState?
    private(set) var croppedBits: (provider: CGDataProvider, stride: Int, offset: Int)?
    private let decodeStorage: UnsafeMutablePointer<CGFloat>?
    public var decode: UnsafePointer<CGFloat>? { decodeStorage.map { UnsafePointer($0) } }
    private init(width: Int, height: Int, component: Int, pixel: Int, stride: Int, space: CGColorSpace?, bitmap: CGBitmapInfo, provider: CGDataProvider, decode: UnsafePointer<CGFloat>?, interpolate: Bool, intent: CGColorRenderingIntent, utType: CFString? = nil) {
        self.width = width
        self.height = height
        self.bitsPerComponent = component
        self.bitsPerPixel = pixel
        self.bytesPerRow = stride
        self.colorSpace = space
        self.bitmapInfo = bitmap
        self.dataProvider = provider
        provider.imageOwners += 1
        self.shouldInterpolate = interpolate
        self.renderingIntent = intent
        self.utType = utType // Raw images have no encoded type (memo U9).
        if let decode {
            let count = (space?.numberOfComponents ?? 1) * 2
            let storage = UnsafeMutablePointer<CGFloat>.allocate(capacity: count)
            storage.initialize(from: decode, count: count)
            decodeStorage = storage
        } else { decodeStorage = nil }
    }
    deinit {
        dataProvider?.imageOwners -= 1
        decodeStorage?.deallocate()
    }
    private static func rowBytes(_ width: Int, _ pixel: Int) -> Int? {
        guard width > 0, pixel > 0 else { return nil }
        let (bits, overflow) = width.multipliedReportingOverflow(by: pixel)
        guard !overflow else { return nil }
        return bits / 8 + (bits % 8 == 0 ? 0 : 1)
    }
    private static func validSize(width: Int, height: Int, pixel: Int, stride: Int, provider: CGDataProvider) -> Bool {
        guard height > 0, let row = rowBytes(width, pixel), stride >= row else { return false }
        let (prefix, overflow) = stride.multipliedReportingOverflow(by: height - 1)
        guard !overflow, prefix <= Int.max - row else { return false }
        return provider.length.map { $0 >= prefix + row } ?? true
    }
    public convenience init?(width: Int, height: Int, bitsPerComponent: Int, bitsPerPixel: Int, bytesPerRow: Int, space: CGColorSpace, bitmapInfo: CGBitmapInfo, provider: CGDataProvider, decode: UnsafePointer<CGFloat>?, shouldInterpolate: Bool, intent: CGColorRenderingIntent) {
        // An image in a pattern space is not observed.
        if space.model == .pattern { nashiUnimplemented("CGImage.init(width:height:bitsPerComponent:bitsPerPixel:bytesPerRow:space:bitmapInfo:provider:decode:shouldInterpolate:intent:)") }
        let alpha = bitmapInfo.rawValue & 31
        let format = bitmapInfo.rawValue & 983040
        let components = space.numberOfComponents + (alpha == 0 ? 0 : 1)
        guard alpha < 7, Self.validSize(width: width, height: height, pixel: bitsPerPixel, stride: bytesPerRow, provider: provider) else { return nil }
        var bitmap = bitmapInfo
        let bpc = bitsPerComponent
        if space.numberOfComponents == 3 && bpc == 5 && bitsPerPixel == 16 && (alpha == 6 || format == 131072 && alpha == 0) {
            if format == 0 { bitmap = CGBitmapInfo(rawValue: bitmapInfo.rawValue | 65536) }
            else if format != 65536 && format != 131072 { return nil }
        } else if space.numberOfComponents == 3 && bpc == 10 && bitsPerPixel == 32 && format == 196608 && (alpha == 5 || alpha == 6) {
            // Packed 10-bit RGB uses the remaining two bits as padding.
        } else {
            guard [1, 2, 4, 8, 16, 32].contains(bpc), bitsPerPixel == bpc * components, format == 0 else { return nil }
            if bpc < 8 && (components != 1 || alpha != 0) { return nil }
            if bitmapInfo.contains(.floatComponents) && bpc != 16 && bpc != 32 { return nil }
        }
        self.init(width: width, height: height, component: bpc, pixel: bitsPerPixel, stride: bytesPerRow, space: space, bitmap: bitmap, provider: provider, decode: decode, interpolate: shouldInterpolate, intent: intent)
    }
    public convenience init?(maskWidth: Int, height: Int, bitsPerComponent: Int, bitsPerPixel: Int, bytesPerRow: Int, provider: CGDataProvider, decode: UnsafePointer<CGFloat>?, shouldInterpolate: Bool) {
        guard [1, 2, 4, 8].contains(bitsPerComponent), bitsPerPixel == bitsPerComponent || bitsPerPixel == 8,
              Self.validSize(width: maskWidth, height: height, pixel: bitsPerPixel, stride: bytesPerRow, provider: provider) else { return nil }
        var source = provider
        var stride = bytesPerRow
        if bitsPerPixel != bitsPerComponent {
            guard let data = provider.nashiBytes, let row = Self.rowBytes(maskWidth, bitsPerComponent) else { return nil }
            stride = row
            var packed = Data(count: row * height)
            for y in 0..<height {
                for x in 0..<maskWidth {
                    let sample = data[y * bytesPerRow + x] >> (8 - bitsPerComponent)
                    let bit = x * bitsPerComponent
                    packed[y * row + bit / 8] |= sample << (8 - bitsPerComponent - bit % 8)
                }
            }
            guard let converted = CGDataProvider(bytes: packed) else { return nil }
            source = converted
        }
        self.init(width: maskWidth, height: height, component: bitsPerComponent, pixel: bitsPerComponent, stride: stride, space: nil, bitmap: [], provider: source, decode: decode, interpolate: shouldInterpolate, intent: .defaultIntent)
    }
    public static func == (lhs: CGImage, rhs: CGImage) -> Bool { lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }
    public func copy() -> CGImage? {
        let result = duplicate(space: colorSpace, width: width, height: height, stride: bytesPerRow, provider: dataProvider!)
        result.croppedBits = croppedBits
        result.maskState = maskState
        return result
    }
    public func copy(colorSpace: CGColorSpace) -> CGImage? {
        if colorSpace.model == .pattern { nashiUnimplemented("CGImage.copy(colorSpace:)") }
        guard !isMask, colorSpace.numberOfComponents == self.colorSpace?.numberOfComponents else { return nil }
        if colorSpace == self.colorSpace { return self }
        let result = duplicate(space: colorSpace, width: width, height: height, stride: bytesPerRow, provider: dataProvider!)
        result.croppedBits = croppedBits
        result.maskState = maskState
        return result
    }
    private func duplicate(space: CGColorSpace?, width: Int, height: Int, stride: Int, provider: CGDataProvider) -> CGImage {
        CGImage(width: width, height: height, component: bitsPerComponent, pixel: bitsPerPixel, stride: stride, space: space, bitmap: bitmapInfo, provider: provider, decode: decode, interpolate: shouldInterpolate, intent: renderingIntent, utType: utType)
    }
    // The public perturbation observations in U16 describe reads of the remaining
    // packed length over source-stride spans. A split packed row terminates readback.
    private static func repack(_ bytes: Data, start: Int, sourceStride: Int,
                               packedStride: Int, height: Int, shift: Int) -> Data {
        var result = Data()
        let (total, overflow) = height.multipliedReportingOverflow(by: packedStride)
        guard !overflow else { return result }
        var remaining = total
        var offset = start
        while remaining > 0 && offset < bytes.count {
            let request = remaining
            var span = request
            while span > 0 && offset < bytes.count {
                let available = min(packedStride, span, bytes.count - offset)
                if available < packedStride && available == span {
                    // A request ending inside a row continues at the next request's
                    // source position. Only the adjacent-byte pairs are returned.
                    var raw = Array(bytes[offset..<offset + available])
                    let (skip, skipOverflow) = (request / packedStride).multipliedReportingOverflow(by: sourceStride - packedStride)
                    let (next, nextOverflow) = (offset + available).addingReportingOverflow(skip)
                    if !skipOverflow && !nextOverflow && next < bytes.count {
                        let count = min(packedStride - available, bytes.count - next)
                        raw.append(contentsOf: bytes[next..<next + count])
                    }
                    for i in 0..<max(0, raw.count - 1) {
                        result.append((raw[i] << shift) | (raw[i + 1] >> (8 - shift)))
                    }
                    return result
                }
                for i in 0..<available {
                    var sample = bytes[offset + i] << shift
                    if i + 1 < available { sample |= bytes[offset + i + 1] >> (8 - shift) }
                    result.append(sample)
                }
                remaining -= available
                let (next, nextOverflow) = offset.addingReportingOverflow(sourceStride)
                if nextOverflow { return result }
                offset = next
                span = max(0, span - sourceStride)
            }
            let (skip, skipOverflow) = (request / packedStride).multipliedReportingOverflow(by: sourceStride - packedStride)
            let (next, nextOverflow) = offset.addingReportingOverflow(skip)
            if skipOverflow || nextOverflow { break }
            offset = next
        }
        return result
    }

    public func cropping(to rect: CGRect) -> CGImage? {
        let bounds = CGRect(x: 0, y: 0, width: width, height: height)
        if rect.isInfinite { return self }
        guard !rect.isNull, rect.origin.x.isFinite, rect.origin.y.isFinite, rect.size.width.isFinite, rect.size.height.isFinite else { return nil }
        let crop = rect.integral.intersection(bounds)
        guard !crop.isNull, crop.width > 0, crop.height > 0 else { return nil }
        if crop == bounds { return self }
        // A crop of a mask of another size is not observed.
        if case .image(let mask, nil) = maskState, mask.width != width || mask.height != height {
            nashiUnimplemented("CGImage.cropping(to:)")
        }
        let x = Int(crop.minX), y = Int(crop.minY), w = Int(crop.width), h = Int(crop.height)
        guard let row = Self.rowBytes(w, bitsPerPixel), let bytes = dataProvider?.nashiBytes else { return nil }
        let start = y * bytesPerRow + x * bitsPerPixel / 8
        let shift = x * bitsPerPixel % 8
        var stride = bytesPerRow
        var cropped: Data
        if shift == 0 {
            let end = start + (h - 1) * stride + row
            guard end <= bytes.count else { return nil }
            cropped = bytes.subdata(in: start..<end)
        } else {
            let packedRow = (w * bitsPerPixel + shift + 7) / 8
            stride = packedRow
            cropped = Self.repack(bytes, start: start, sourceStride: bytesPerRow,
                                  packedStride: packedRow, height: h, shift: shift)
        }
        guard let provider = CGDataProvider(bytes: cropped) else { return nil }
        let result = duplicate(space: colorSpace, width: w, height: h, stride: stride, provider: provider)
        if case .image(let mask, let origin) = maskState {
            result.maskState = .image(mask, crop: ((origin?.x ?? 0) + x, (origin?.y ?? 0) + y))
        } else {
            result.maskState = maskState
        }
        if shift != 0 || croppedBits != nil {
            let source = croppedBits ?? (dataProvider!, bytesPerRow, 0)
            result.croppedBits = (source.provider, source.stride,
                                  source.offset + y * source.stride * 8 + x * bitsPerPixel)
        }
        return result
    }
}
