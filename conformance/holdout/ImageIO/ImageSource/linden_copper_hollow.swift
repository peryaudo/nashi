// SPDX-License-Identifier: Apache-2.0
// Pillow quality-100 CMYK JPEG, one constant 8 x 8 block per nominal input.
// The second byte stream removes only the Adobe APP14 marker from the first.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_linden_copper_hollow(_ r: Recorder) {
    let nominal = [[13, 71, 219, 31], [220, 96, 15, 175], [128, 128, 128, 128], [19, 0, 0, 0], [0, 37, 0, 0], [0, 0, 201, 0], [0, 0, 0, 93]]
    r.record("nominal", nominal)
    let marked = Data(base64Encoded: "/9j/7gAOQWRvYmUAZAAAAAAA/9sAQwABAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEB/8AAFAgACAA4BEMRAE0RAFkRAEsRAP/EAB8AAAEFAQEBAQEBAAAAAAAAAAABAgMEBQYHCAkKC//EALUQAAIBAwMCBAMFBQQEAAABfQECAwAEEQUSITFBBhNRYQcicRQygZGhCCNCscEVUtHwJDNicoIJChYXGBkaJSYnKCkqNDU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6g4SFhoeIiYqSk5SVlpeYmZqio6Slpqeoqaqys7S1tre4ubrCw8TFxsfIycrS09TV1tfY2drh4uPk5ebn6Onq8fLz9PX29/j5+v/aAA4EQwBNAFkASwAAPwD+5Cv3Ar+R+v7AK/xh6+N6/wBmCv8AN/r+uCvz/r+Hev14r+2iv9ACv9ACv9ACvpivzXooor9KK/xt6KKK/wBkiv5F6//Z")!
    let unmarked = Data(base64Encoded: "/9j/2wBDAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQH/wAAUCAAIADgEQxEATREAWREASxEA/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/9oADgRDAE0AWQBLAAA/AP7kK/cCv5H6/sAr/GHr43r/AGYK/wA3+v64K/P+v4d6/Xiv7aK/0AK/0AK/0AK+mK/Neiiiv0or/G3ooor/AGSK/kXr/9k=")!
    for (label, data) in [("adobe", marked), ("no_adobe", unmarked)] {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            r.record(label, nil)
            continue
        }
        r.record(label + "_layout", [image.width, image.height, image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow, Int(image.alphaInfo.rawValue), Int(image.bitmapInfo.rawValue)])
        r.record(label + "_space", image.colorSpace.flatMap { $0.name }.map { String(describing: $0) })
        r.record(label + "_model", image.colorSpace?.model.rawValue)
        if let space = image.colorSpace {
            r.record(label + "_decode", image.decode.map {
                Array(UnsafeBufferPointer(start: $0, count: space.numberOfComponents * 2)).map { Double($0) }
            })
        }
        guard let provider = image.dataProvider?.data else {
            r.record(label + "_provider", nil)
            continue
        }
        let bytes = Array(provider as Data)
        let y = image.height / 2
        let count = (image.bitsPerPixel + 7) / 8
        let samples = nominal.indices.compactMap { index -> [UInt8]? in
            let x = index * 8 + 4
            guard x < image.width else { return nil }
            let first = y * image.bytesPerRow + x * image.bitsPerPixel / 8
            guard first + count <= bytes.count else { return nil }
            return Array(bytes[first..<(first + count)])
        }
        r.record(label + "_provider", samples)
    }
}
