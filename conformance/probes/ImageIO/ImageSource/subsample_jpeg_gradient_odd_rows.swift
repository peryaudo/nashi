// SPDX-License-Identifier: Apache-2.0
// Pillow JPEG, 33 x 25, gradient RGB fixture; JPEG quality 100, 4:4:4. Row records exclude stride padding.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_subsample_jpeg_gradient_odd_rows(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQH/2wBDAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQH/wAARCAAZACEDAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD+QnwX8BOYgbP+7g+Wc4/KubLs3vy+907r/P5Ly8nd/OeH3iwv3P8AtP8AL9teXn219T668FfAQjyv9CyPl6xn29q+8y7Nvh96227X9b/0nt/dHh74r/wf9p/k151/n219T668FfAQ/usWZzlf+WZAH6V93l2bfCua/wA1/XS3ptpv/dHh74sfwf8AadPd+2v8+2vqfXfgr4CZ8oGzwcrnEZ/ng195l2b25fe7dU393rovx8v7p8PfFj+B/tOl4/bXl59Vr6ntP/ChD/z5/wDjjf8AxFfQ/wBrea/8k/zP6D/4iwv+gp/+Bo+F/BfwE/1QNn6YPlnOPy4r/NzLs3vy+/26r+tFrtvtrov/ADj/AA+8WNaP+0/y/bXlbr3uvQ+u/BXwEP7nFlkfLnMZ9vavu8uzZe7aVvV/p6a/1r/c/h74sfwLYnpD7a8rde+nofXXgr4Cf6oizOfl48sgdvavvMuzf4Vz32va1v6W/a/mf3T4e+LCfsf9p/k0515effT0PrrwV8BP9SDZ4Py9Izn+Rr7vLs3ty+9b5rT/AIZa92/uf90eHvix/B/2nX3Ptr/Pvp6HtX/Cgx/z6H/v2f8ACvof7Yf8z/A/oT/iK7/6CF/4Gv8AM+F/BXwEIMObL0wTGScce1f5uZdm/wAPv9uq19fXW/S2/n/5x3h74sK9D/af5ftrpa/Xpv63PrrwV8Az+5xZ5+7nMZ9vavvMuzZe772um7/rfX/Pt/dHh74sL9x/tNtI/bXlf7lqvM+uvBXwEz5RFnz8uAIyB29q+7y7N/h9++nRr81tfr+Olj+6PD3xY/gXxPSP215X69Fr6n134K+An+qBsgCdv/LI5/ka+8y7N7W97tbVfL73vra3bc/unw98WP4F8T0j9teV+vbX1Paf+FBj/n0P/fs/4V9D/a//AE8/D/gH9B/8RY/6i/8Ayb/7Y/FvwZ1h+i/zr/P/AC37PyP+BTw+3oei/KJ9eeCukX0H8q+5y7ePpH8kf3R4fb0PRflE+ufBH/LH/gP9K+9y/wD5d/4on90eH29D0X5RPrrwX96L/gP8hX3WW/Z+R/dPh7tR/wC3P/ST2qvpD+gj/9k=")!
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
