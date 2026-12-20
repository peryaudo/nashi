// SPDX-License-Identifier: Apache-2.0
// RGB8 APNG, 15 x 11, separate default IDAT without fcTL.
// Solid default RGB (241, 61, 97); animation frames in encoded order [(15, 112, 195), (124, 199, 23), (71, 29, 173)].
// Full canvas source blend with no disposal.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_maple_saffron_hollow(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAA8AAAALCAIAAAAvJUALAAAACGFjVEwAAAADAAAAAM7tusAAAAAUSURBVHicY/hom0g8YhhVPWxUAwCVKwE7THxdwwAAABpmY1RMAAAAAAAAAA8AAAALAAAAAAAAAAAAAQAKAACpDVtQAAAAGGZkQVQAAAABeJxj4C84TDxiGFU9bFQDALVMz4t1P+fKAAAAGmZjVEwAAAACAAAADwAAAAsAAAAAAAAAAAABAAoAAESbiLkAAAAYZmRBVAAAAAN4nGOoOS5OPGIYVT1sVAMAtPHfA8R2B9IAAAAaZmNUTAAAAAQAAAAPAAAACwAAAAAAAAAAAAEACgAAqVH6wwAAABhmZEFUAAAABXicY3CXXUs8YhhVPWxUAwCvgK/27MFp7QAAAABJRU5ErkJggg==")!
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    let count = CGImageSourceGetCount(source)
    r.record("count", count)
    r.record("primary", CGImageSourceGetPrimaryImageIndex(source))
    guard (0...4).contains(count) else { return }
    // Each request uses a fresh source so previous frame reads cannot affect
    // the mapping at that index. Include the adjacent out-of-range index.
    for index in 0...count {
        let label = "index_\(index)"
        guard let fresh = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateImageAtIndex(fresh, index, nil) else {
            r.record(label, nil)
            continue
        }
        r.record(label + "_layout", [image.width, image.height, image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow, Int(image.alphaInfo.rawValue)])
        guard let provider = image.dataProvider?.data else {
            r.record(label + "_provider", nil)
            continue
        }
        let bytes = Array(provider as Data)
        let points = [(image.width / 4, image.height / 4), (image.width / 2, image.height / 2)]
        let count = (image.bitsPerPixel + 7) / 8
        let samples = points.compactMap { x, y -> [UInt8]? in
            let first = y * image.bytesPerRow + x * image.bitsPerPixel / 8
            guard first + count <= bytes.count else { return nil }
            return Array(bytes[first..<(first + count)])
        }
        r.record(label + "_provider", samples)
    }
}
