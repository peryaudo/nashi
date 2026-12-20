// SPDX-License-Identifier: Apache-2.0
// RGB8 APNG, 12 x 8, separate default IDAT without fcTL.
// Solid default RGB (203, 29, 61); animation frames in encoded order [(31, 181, 73), (97, 45, 211), (239, 159, 23)].
// Full canvas source blend with no disposal.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_apng_separate_default_three(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAwAAAAICAIAAABChommAAAACGFjVEwAAAADAAAAAM7tusAAAAARSURBVHicYzgta0sQMYwqAgC/mW3h8SdPIAAAABpmY1RMAAAAAAAAAAwAAAAIAAAAAAAAAAAAAQAKAAAbJreAAAAAFWZkQVQAAAABeJxjkN/qSRAxjCoCAL57auEPYgkaAAAAGmZjVEwAAAACAAAADAAAAAgAAAAAAAAAAAABAAoAAPawZGkAAAAVZmRBVAAAAAN4nGNI1L1MEDGMKgIAYlyEYT8v87QAAAAaZmNUTAAAAAQAAAAMAAAACAAAAAAAAAAAAAEACgAAG3oWEwAAABVmZEFUAAAABXicY3g/X5wgYhhVBACc/Z3h9ABEBwAAAABJRU5ErkJggg==")!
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
