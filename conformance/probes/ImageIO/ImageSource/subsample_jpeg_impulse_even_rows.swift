// SPDX-License-Identifier: Apache-2.0
// Pillow JPEG, 32 x 24, impulse RGB fixture; JPEG quality 100, 4:4:4. Row records exclude stride padding.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_subsample_jpeg_impulse_even_rows(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQH/2wBDAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQH/wAARCAAYACADAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD+B+50bToPCujeIYvFnh+81fVPEHibRr7wLbW3ipfFXhzTtB07wnfaX4s1m8vPDNr4Jn8P+NLnxHrGj+Gbbw94x13xVa6j4C8WS+MfDPhPSLzwLqnjQA5+gAoAKACgAoA6DxZbeFbPxV4ms/Aus+IPEfgm18QazbeDvEPizwzp3gvxVrvhWDUbmLw9rPibwdo/izx7pHhPxBqmkLZ32s+GdL8deNNO0LUZ7nS7HxZ4jtrWLWLwA5+gAoAKACgAoA//2Q==")!
    for factor in [1, 2, 3, 4, 8, 16] {
        let label = "factor_\(factor)"
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, [kCGImageSourceSubsampleFactor: factor] as CFDictionary) else {
            r.record(label, nil)
            continue
        }
        r.record(label + "_layout", [image.width, image.height, image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow, Int(image.alphaInfo.rawValue), Int(image.bitmapInfo.rawValue)])
        guard let data = image.dataProvider?.data else { r.record(label + "_rows", nil); continue }
        let bytes = Array(data as Data)
        let rowLength = (image.width * image.bitsPerPixel + 7) / 8
        guard rowLength <= image.bytesPerRow, bytes.count >= image.bytesPerRow * (image.height - 1) + rowLength else {
            r.record(label + "_rows", nil)
            continue
        }
        r.record(label + "_rows", (0..<image.height).map { y in
            let start = y * image.bytesPerRow
            return Array(bytes[start..<(start + rowLength)])
        })
    }
}
