// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, 48 x 32, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35).
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_properties_png_palette(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAADAAAAAgCAMAAABjCgsuAAACplBMVEUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAzAABmAACZAADMAAD/AAAAMwAzMwBmMwCZMwDMMwD/MwAAZgAzZgBmZgCZZgDMZgD/ZgAAmQAzmQBmmQCZmQDMmQD/mQAAzAAzzABmzACZzADMzAD/zAAA/wAz/wBm/wCZ/wDM/wD//wAAADMzADNmADOZADPMADP/ADMAMzMzMzNmMzOZMzPMMzP/MzMAZjMzZjNmZjOZZjPMZjP/ZjMAmTMzmTNmmTOZmTPMmTP/mTMAzDMzzDNmzDOZzDPMzDP/zDMA/zMz/zNm/zOZ/zPM/zP//zMAAGYzAGZmAGaZAGbMAGb/AGYAM2YzM2ZmM2aZM2bMM2b/M2YAZmYzZmZmZmaZZmbMZmb/ZmYAmWYzmWZmmWaZmWbMmWb/mWYAzGYzzGZmzGaZzGbMzGb/zGYA/2Yz/2Zm/2aZ/2bM/2b//2YAAJkzAJlmAJmZAJnMAJn/AJkAM5kzM5lmM5mZM5nMM5n/M5kAZpkzZplmZpmZZpnMZpn/ZpkAmZkzmZlmmZmZmZnMmZn/mZkAzJkzzJlmzJmZzJnMzJn/zJkA/5kz/5lm/5mZ/5nM/5n//5kAAMwzAMxmAMyZAMzMAMz/AMwAM8wzM8xmM8yZM8zMM8z/M8wAZswzZsxmZsyZZszMZsz/ZswAmcwzmcxmmcyZmczMmcz/mcwAzMwzzMxmzMyZzMzMzMz/zMwA/8wz/8xm/8yZ/8zM/8z//8wAAP8zAP9mAP+ZAP/MAP//AP8AM/8zM/9mM/+ZM//MM///M/8AZv8zZv9mZv+ZZv/MZv//Zv8Amf8zmf9mmf+Zmf/Mmf//mf8AzP8zzP9mzP+ZzP/MzP//zP8A//8z//9m//+Z///M//////91g91EAAACQ0lEQVR4nG1SsZKrMAz0p0Bz9KRxumPGPGZITxqngyb8FGnCj9w18FO3K8kmmZexYxkirXZXOO8H72Pto6/j632aPy83MKuOumuvGy/n5v5pTU5ArcLSpdNn/GZ23l99fdNde91XlE7d2M3f8/s5z5MTxAHA8S3WnxuQUnyjrpLOEZS+sUagHnEkJWSeIzNO0Z8H2wBpZmJ2ht2pgAkdoPY/k7ClAxjI2RBb7zNdStyPcdzqCMRRkGduRu2ZXQIvpIHODeVQMv0jh9H4qwL+XBoDafA32MRJfEw6mqSjG12ac32YeqIJkq70IbXLOkBJedClk4+nNHF1nbhYNmW+cjaGlw76gsgiYpzvk8oYO+mgLpKWajjTgwEfHzROYNJN0qFRISiI4HJNvK5e+uDMLEZ+Q2R35+c1uce2Luv2eHL9Ph+4/eJxX6pQ9CHgbIs2tH0ZynBhdMxhli2px9rDpS0vRdtzlT2zq8DoHptirz8r4r4gci2XIjCtaL/aAtA4WynTDkAk6iL5wnAv2ipoStmzhB1QFpwgCyepSV0WRU3pZY5OkNfEK3fZSZ+MlFefo5N/BVs9kifcBT/nv3R4qgLjI47JkxAWTOWV5DjNWI0PFaETPKsODZQrXRjFpWeahPlFXxXdrKny08UZpsxr12lzJoui2yS0ArHsnXqCChyqBbfluYbMxtSKz4dLNo00hX0xh1IXU9Bml6xqU07JpSp3MY++1KV12YxYSv9JlJIEHQhopa/Vvu0tcVp1UodTvJPfH1CCVDQqvYA3AAAAAElFTkSuQmCC")!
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
