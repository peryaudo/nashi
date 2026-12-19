// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, 48 x 32, 16-bit gray samples 12345 and 32768 or four flat RGB palette quadrants with transparent index 0.
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_properties_png_palette_transparency(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAADAAAAAgCAMAAABjCgsuAAACplBMVEUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAzAABmAACZAADMAAD/AAAAMwAzMwBmMwCZMwDMMwD/MwAAZgAzZgBmZgCZZgDMZgD/ZgAAmQAzmQBmmQCZmQDMmQD/mQAAzAAzzABmzACZzADMzAD/zAAA/wAz/wBm/wCZ/wDM/wD//wAAADMzADNmADOZADPMADP/ADMAMzMzMzNmMzOZMzPMMzP/MzMAZjMzZjNmZjOZZjPMZjP/ZjMAmTMzmTNmmTOZmTPMmTP/mTMAzDMzzDNmzDOZzDPMzDP/zDMA/zMz/zNm/zOZ/zPM/zP//zMAAGYzAGZmAGaZAGbMAGb/AGYAM2YzM2ZmM2aZM2bMM2b/M2YAZmYzZmZmZmaZZmbMZmb/ZmYAmWYzmWZmmWaZmWbMmWb/mWYAzGYzzGZmzGaZzGbMzGb/zGYA/2Yz/2Zm/2aZ/2bM/2b//2YAAJkzAJlmAJmZAJnMAJn/AJkAM5kzM5lmM5mZM5nMM5n/M5kAZpkzZplmZpmZZpnMZpn/ZpkAmZkzmZlmmZmZmZnMmZn/mZkAzJkzzJlmzJmZzJnMzJn/zJkA/5kz/5lm/5mZ/5nM/5n//5kAAMwzAMxmAMyZAMzMAMz/AMwAM8wzM8xmM8yZM8zMM8z/M8wAZswzZsxmZsyZZszMZsz/ZswAmcwzmcxmmcyZmczMmcz/mcwAzMwzzMxmzMyZzMzMzMz/zMwA/8wz/8xm/8yZ/8zM/8z//8wAAP8zAP9mAP+ZAP/MAP//AP8AM/8zM/9mM/+ZM//MM///M/8AZv8zZv9mZv+ZZv/MZv//Zv8Amf8zmf9mmf+Zmf/Mmf//mf8AzP8zzP9mzP+ZzP/MzP//zP8A//8z//9m//+Z///M//////91g91EAAAAAXRSTlMAQObYZgAAAkNJREFUeJxtUrGSqzAM9KdAc/SkcbpjxjxmSE8ap4Mm/BRpwo/cNfBTtyvJJpmXsWMZIq12VzjvB+9j7aOv4+t9mj8vNzCrjrprrxsv5+b+aU1OQK3C0qXTZ/xmdt5ffX3TXXvdV5RO3djN3/P7Oc+TE8QBwPEt1p8bkFJ8o66SzhGUvrFGoB5xJCVkniMzTtGfB9sAaWZidobdqYAJHaD2P5OwpQMYyNkQW+8zXUrcj3Hc6gjEUZBnbkbtmV0CL6SBzg3lUDL9I4fR+KsC/lwaA2nwN9jESXxMOpqkoxtdmnN9mHqiCZKu9CG1yzpASXnQpZOPpzRxdZ24WDZlvnI2hpcO+oLIImKc75PKGDvpoC6Slmo404MBHx80TmDSTdKhUSEoiOByTbyuXvrgzCxGfkNkd+fnNbnHti7r9nhy/T4fuP3icV+qUPQh4GyLNrR9GcpwYXTMYZYtqcfaw6UtL0Xbc5U9s6vA6B6bYq8/K+K+IHItlyIwrWi/2gLQOFsp0w5AJOoi+cJwL9oqaErZs4QdUBacIAsnqUldFkVN6WWOTpDXxCt32UmfjJRXn6OTfwVbPZIn3AU/5790eKoC4yOOyZMQFkzlleQ4zViNDxWhEzyrDg2UK10YxaVnmoT5RV8V3ayp8tPFGabMa9dpcyaLotsktAKx7J16ggocqgW35bmGzMbUis+HSzaNNIV9MYdSF1PQZpesalNOyaUqdzGPvtSlddmMWEr/SZSSBB0IaKWv1b7tLXFadVKHU7yT3x9QglQ0Kr2ANwAAAABJRU5ErkJggg==")!
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    func json(_ object: Any) -> Any {
        if let dictionary = object as? [String: Any] {
            return dictionary.mapValues(json)
        }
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
    r.record("container", CGImageSourceCopyProperties(source, nil).map { json($0 as NSDictionary) })
    for i in 0..<CGImageSourceGetCount(source) {
        r.record("frame_\(i)", CGImageSourceCopyPropertiesAtIndex(source, i, nil).map { json($0 as NSDictionary) })
    }
}
