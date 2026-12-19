// SPDX-License-Identifier: Apache-2.0
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_jpeg_to_jpeg_nested_remove(_ r: Recorder) {
    func image(_ width: Int = 48, _ height: Int = 32, _ shift: Int = 0, _ alpha: Bool = false, _ gradient: Bool = false, _ spaceName: CFString = CGColorSpace.sRGB) -> CGImage {
        let colors: [[UInt8]] = [[210,35,70], [40,180,90], [25,80,220], [230,170,35]]
        var bytes: [UInt8] = []
        for y in 0..<height {
            for x in 0..<width {
                let quadrant = (x >= width/2 ? 1 : 0) + (y >= height/2 ? 2 : 0)
                let color = colors[(quadrant + shift) % colors.count]
                let opacity: UInt8 = alpha ? [255,128,0,255][quadrant] : 255
                let rgb = gradient ? [UInt8((x*19+y*7)%256), UInt8((x*3+y*23)%256), UInt8((x*11+y*13)%256)] : color
                bytes.append(contentsOf: rgb)
                if alpha { bytes.append(opacity) }
            }
        }
        let provider = CGDataProvider(data: Data(bytes) as CFData)!
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: alpha ? 32 : 24, bytesPerRow: width*(alpha ? 4 : 3), space: CGColorSpace(name: spaceName)!, bitmapInfo: CGBitmapInfo(rawValue: alpha ? CGImageAlphaInfo.last.rawValue : CGImageAlphaInfo.none.rawValue), provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    }
    func json(_ object: Any) -> Any {
        if let dictionary = object as? [String: Any] { return dictionary.mapValues(json) }
        if let array = object as? [Any] { return array.map(json) }
        if let number = object as? NSNumber {
            if CFGetTypeID(number) == CFBooleanGetTypeID() { return number.boolValue }
            if ["d", "f"].contains(String(cString: number.objCType)) { return number.doubleValue }
            return number.int64Value
        }
        if let string = object as? String { return string }
        if let bytes = object as? Data { return Array(bytes) }
        return String(describing: object)
    }
    func observe(_ data: Data, prefix: String = "") {
        r.record(prefix + "empty", data.isEmpty)
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { r.record(prefix + "readable", false); return }
        r.record(prefix + "readable", true)
        let type = CGImageSourceGetType(source).map { String(describing: $0) }
        r.record(prefix + "type", type)
        r.record(prefix + "count", CGImageSourceGetCount(source))
        r.record(prefix + "status", CGImageSourceGetStatus(source).rawValue)
        func properties(_ properties: CFDictionary?, _ label: String) {
            guard let properties, var dictionary = (properties as NSDictionary) as? [String: Any] else { r.record(prefix + label, nil); return }
            if let size = dictionary.removeValue(forKey: String(describing: kCGImagePropertyFileSize)) as? NSNumber {
                r.record(prefix + label + "_fileSizeMatches", size.intValue == data.count)
            }
            r.record(prefix + label, json(dictionary))
        }
        properties(CGImageSourceCopyProperties(source, nil), "container")
        for i in 0..<CGImageSourceGetCount(source) {
            let label = "frame_\(i)"
            r.record(prefix + label + "_status", CGImageSourceGetStatusAtIndex(source, i).rawValue)
            properties(CGImageSourceCopyPropertiesAtIndex(source, i, nil), label)
            guard let decoded = CGImageSourceCreateImageAtIndex(source, i, nil) else { r.record(prefix + label + "_decoded", false); continue }
            let w = decoded.width, h = decoded.height
            r.record(prefix + label + "_size", [w,h])
            r.record(prefix + label + "_layout", [decoded.bitsPerComponent, decoded.bitsPerPixel, Int(decoded.alphaInfo.rawValue)])
            let points = [(w/4,h/4),(3*w/4,h/4),(w/4,3*h/4),(3*w/4,3*h/4)]
            if type == "public.png", let bytes = decoded.dataProvider?.data {
                let raw = Array(bytes as Data)
                let stride = (decoded.bitsPerPixel+7)/8
                r.record(prefix + label + "_provider", points.compactMap { x,y -> [UInt8]? in
                    let offset = y*decoded.bytesPerRow+x*decoded.bitsPerPixel/8
                    guard offset+stride <= raw.count else { return nil }
                    return Array(raw[offset..<offset+stride])
                })
            }
            guard let context = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue), let memory = context.data else { continue }
            context.draw(decoded, in: CGRect(x: 0, y: 0, width: w, height: h))
            let bytes = memory.assumingMemoryBound(to: UInt8.self)
            let samples = points.map { x,y in (0..<4).map { bytes[y*w*4+x*4+$0] } }
            if type == "public.jpeg" { r.record(prefix + label + "_drawn", samples.map { $0.map { Double($0)/255 } }, as: .sample) }
            else { r.record(prefix + label + "_drawn", samples) }
        }
    }
    let input = NSMutableData()
    guard let original = CGImageDestinationCreateWithData(input as CFMutableData, "public.jpeg" as CFString, 1, nil) else { r.record("inputCreated", false); return }
    let metadata: [String: Any] = [String(describing: kCGImagePropertyTIFFDictionary): [String(describing: kCGImagePropertyTIFFOrientation): 6, String(describing: kCGImagePropertyTIFFXResolution): 144, String(describing: kCGImagePropertyTIFFYResolution): 72, String(describing: kCGImagePropertyTIFFResolutionUnit): 2], String(describing: kCGImagePropertyOrientation): 6, String(describing: kCGImagePropertyDPIWidth): 144, String(describing: kCGImagePropertyDPIHeight): 72, String(describing: kCGImageDestinationLossyCompressionQuality): 1.0, String(describing: kCGImagePropertyPNGDictionary): [String(describing: kCGImagePropertyPNGTitle): "Original", String(describing: kCGImagePropertyPNGAuthor): "Author"]]
    CGImageDestinationAddImage(original, image(), metadata as CFDictionary)
    guard CGImageDestinationFinalize(original), let source = CGImageSourceCreateWithData(input as CFData, nil) else { r.record("inputCreated", false); return }
    observe(input as Data, prefix: "input_")
    let data = NSMutableData()
    guard let destination = CGImageDestinationCreateWithData(data as CFMutableData, "public.jpeg" as CFString, 1, nil) else { r.record("created", false); return }
    CGImageDestinationAddImageFromSource(destination, source, 0, [String(describing: kCGImagePropertyTIFFDictionary): [String(describing: kCGImagePropertyTIFFOrientation): NSNull()]] as CFDictionary)
    r.record("finalized", CGImageDestinationFinalize(destination))
    observe(data as Data)
    if let output = CGImageSourceCreateWithData(data as CFData, nil), let a = CGImageSourceCreateImageAtIndex(source, 0, nil), let b = CGImageSourceCreateImageAtIndex(output, 0, nil) {
        r.record("sameProviderPixels", a.dataProvider?.data.map { $0 as Data } == b.dataProvider?.data.map { $0 as Data })
    }
}
