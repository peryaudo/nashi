// SPDX-License-Identifier: Apache-2.0
// Pillow JPEG, 32 x 24, gradient RGB fixture; JPEG quality 100, 4:4:4. Row records exclude stride padding.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_subsample_jpeg_gradient_even_rows(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQH/2wBDAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQH/wAARCAAYACADAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD+RfwR+z//AKn/AEL+7/yz+ntXLlubv3ffd7d/6+/f5nzfh34t/wAH/av5Pt/4fM+wPBH7P/8Aqf8AQv7v/LP6e1ff5bm/w3k9v5vw9O/5H93eHni3rhv9p0XIvj8o+Z9geCP2f/8AU/6F/d/5Z/T2r77Lc3+G8lsra/1p2X3M/u7w68W/92/2r+X7fp5n2B4I/Z//ANT/AKF/d/5Z/T2r77Lc3+H31t/Xz8vwP7w8OvFv/dv9q/l+36eZ8/8Agj9n/wD1P+hf3f8Aln9Pav8APDLc4Xu+8u2/9WXnsf8An4+Hfi7rQX1ndxXx9reZ9geCP2f/APU/6F/d/wCWf09q+/y3OV7vveXX7/Ty3P7v8O/F2/1d/Wd+V29p2S8+vfofYHgj9n//AFP+hf3f+Wf09q++y3OX7uvl0+/18tj+7vDvxdt9X/2nblfx92l+B9geCP2f/wDU/wChf3f+Wf09q+/y3OX7vveW6X+etl8tfNv+7/Drxdt7D/afh5Pt73seAeCP2fj+5/0A/wAP/LI+3tX+eGW5wvd9+1mvL0+Xrq+zP/Py8O/FxXw/+1dU/j6XWu59geCP2fj+5/0A/wAP/LI+3tX32W5x8N57NP4lptr5eS27M/u/w68XF/s3+1fy/b9PPyZ9geCP2fj+5/0A/wAP/LI+3tX32W5wvd99Wvf4v618/l5n93eHni2rYf8A2pXfKvj815+v49j7A8Efs/H9z/oB/h/5ZH29q+/y3OPh99b97/16n93eHfi5/B/2r+T7fp5n/9k=")!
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
