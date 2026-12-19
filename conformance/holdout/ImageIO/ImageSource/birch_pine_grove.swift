// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 56 x 42.
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_birch_pine_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAEBAQEBAQEBAQEBAQECAgMCAgICAgQDAwIDBQQFBQUEBAQFBgcGBQUHBgQEBgkGBwgICAgIBQYJCgkICgcICAj/2wBDAQEBAQICAgQCAgQIBQQFCAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAj/wAARCAAqADgDAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD816/Hz/qoCgAoA+lP2ef+Zv8A+3T/ANq183xD9j5/of8ANf8A6Qz/AM0h/wB1D/3SPpSvmz/mvCgAoA/Nev0g/wDSgCgAoA+lP2ef+Zv/AO3T/wBq183xD9j5/of81/8ApDP/ADSH/dQ/90j6Ur5s/wCa8KACgD8tv+Elsf8Anld/98r/AI1/qz/xTO47/wCgvCf+DK3/AMzn/ZZ/xWf8Lv8AoAzD/wAFYf8A+ag/4SWx/wCeV3/3yv8AjR/xTO47/wCgvCf+DK3/AMzh/wAVn/C7/oAzD/wVh/8A5qD/AISWx/55Xf8A3yv+NH/FM7jv/oLwn/gyt/8AM4f8Vn/C7/oAzD/wVh//AJqPuj9i3wNq3xV/4WV/wj1xp1n9g/s/zvtrsm7zPtG3bsVs/wCrbOcdR1r/AD9+nVwNi/A/+yv9bJRr/wBoe39n9Xbnb2Hsefn9qqNr+2jy8vNe0r2sr/wL9OPiKh9K3+y/+Idp4X+x/b+2+u2p831r2Ps/ZeweJvb6tPn5uS14cvNd8v3R/wAM0eO/+gt4S/7/AM3/AMar/P3/AIm/4a/58V//AAGn/wDLT+Bf+KUfiJ/0G4L/AMGV/wD5mD/hmjx3/wBBbwl/3/m/+NUf8Tf8Nf8APiv/AOA0/wD5aH/FKPxE/wCg3Bf+DK//AMzB/wAM0eO/+gt4S/7/AM3/AMao/wCJv+Gv+fFf/wABp/8Ay0P+KUfiJ/0G4L/wZX/+Zj+fiv8AvLPwcKACgD9dP+CV3/Ndv+4L/wC3tf8AMX/pHP8AzRv/AHUf/dE/1A/Zu/8AM5/7lv8A3OfrpX/MWf6gBQAUAfyL1/6dB/y/hQAUAfrp/wAErv8Amu3/AHBf/b2v+Yv/AEjn/mjf+6j/AO6J/qB+zd/5nP8A3Lf+5z9dK/5iz/UAKACgD+Rev/ToP+X8KACgD9dP+CV3/Ndv+4L/AO3tf8xf+kc/80b/AN1H/wB0T/UD9m7/AMzn/uW/9zn66V/zFn+oAUAFAH//2Q==")!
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
