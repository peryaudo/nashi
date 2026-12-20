// SPDX-License-Identifier: Apache-2.0
// Pillow quality 100, 4:4:4, constant 8 x 8 YCbCr blocks in order: [(137, 128, 72), (137, 128, 184), (137, 145, 128), (137, 111, 128), (137, 132, 130), (137, 124, 126), (2, 145, 72), (253, 111, 184)].
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_orchard_mist_hollow(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQH/2wBDAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQH/wAARCAAIAEADAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD0ig/w/Cg/7gAr+iD/AA/Cv87wCv6oPQCvz8+fP88ev6oP8Tz/AH2K/wA7z/uAP//Z")!
    let label = "image"
    guard let source = CGImageSourceCreateWithData(data as CFData, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
        r.record(label, nil)
        return
    }
    r.record(label + "_layout", [image.width, image.height, image.bitsPerComponent, image.bitsPerPixel, image.bytesPerRow, Int(image.alphaInfo.rawValue), Int(image.bitmapInfo.rawValue)])
    guard let data = image.dataProvider?.data else { r.record(label + "_rows", nil); return }
    let bytes = Array(data as Data)
    let rowLength = (image.width * image.bitsPerPixel + 7) / 8
    guard rowLength <= image.bytesPerRow, bytes.count >= image.bytesPerRow * (image.height - 1) + rowLength else {
        r.record(label + "_rows", nil)
        return
    }
    r.record(label + "_rows", (0..<image.height).map { y in
        let start = y * image.bytesPerRow
        return Array(bytes[start..<(start + rowLength)])
    })
}
