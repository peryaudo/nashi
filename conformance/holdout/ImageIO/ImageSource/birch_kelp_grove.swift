// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 52 x 40.
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_birch_kelp_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAEBAQEBAQEBAQEBAQECAgMCAgICAgQDAwIDBQQFBQUEBAQFBgcGBQUHBgQEBgkGBwgICAgIBQYJCgkICgcICAj/2wBDAQEBAQICAgQCAgQIBQQFCAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAj/wAARCAAoADQDAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD816/Hz/qoCgAoA+3vhB/yTvw9/wBt/wD0fJXxOb/7xL5fkj/iH/a9/wDKRPEP/cp/6g4Y9KrzT/NcKACgD816/SD/ANKAKACgD7e+EH/JO/D3/bf/ANHyV8Tm/wDvEvl+SP8AiH/a9/8AKRPEP/cp/wCoOGPSq80/zXCgAoA/Kv8A4Sj/AKcf/Iv/ANav9tP+KWv/AFPf/LX/AO+D/qw/4rhf9Ux/5e//AHoH/CUf9OP/AJF/+tR/xS1/6nv/AJa//fAf8Vwv+qY/8vf/AL0D/hKP+nH/AMi//Wo/4pa/9T3/AMtf/vgP+K4X/VMf+Xv/AN6H7DfssfA//hYPwH8CeL/+Eo/sj7X9t/0f7F5vl7LyeP7/AJi5zsz0HXFf4G/TV8Sf+IU+JuZ8A+x+ufU/Y/veb2XP7XD0q38PlqcvL7Tl+OV+Xm0vZfxn4r/RV/4mEz/EeL/1/wDsz+0+T/Z/ZfWPZ/V4Rwv8b2lDn5/Yc/8ACjy83L73LzP6C/4Zc/6nn/ymf/ba/ln/AInP/wCpb/5W/wDuR+d/8Uhv+qh/8tP/AL5D/hlz/qef/KZ/9to/4nP/AOpb/wCVv/uQf8Uhv+qh/wDLT/75D/hlz/qef/KZ/wDbaP8Aic//AKlv/lb/AO5B/wAUhv8Aqof/AC0/++T+cuv/AEBD+HwoAKAP6Lv2Ef8Ak1P4V/8AcT/9OV1X/Cj+2T/5SR4j/wC5P/1Awp/vB9DL/k2uW/8Acb/1Iqn11X+Yp/UAUAFAH8i9f+nQf8v4UAFAH9F37CP/ACan8K/+4n/6crqv+FH9sn/ykjxH/wByf/qBhT/eD6GX/Jtct/7jf+pFU+uq/wAxT+oAoAKAP//Z")!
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
