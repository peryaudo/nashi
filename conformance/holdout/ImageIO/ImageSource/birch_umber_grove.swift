// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 54 x 36.
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_birch_umber_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAEBAQEBAQEBAQEBAQECAgMCAgICAgQDAwIDBQQFBQUEBAQFBgcGBQUHBgQEBgkGBwgICAgIBQYJCgkICgcICAj/2wBDAQEBAQICAgQCAgQIBQQFCAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAj/wAARCAAkADYDAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD816/Hz/qoCgAoA+ufgH/yJ+pf9hOT/wBFRV8ln38Zen6s/wCRv9vh/wAnhy3/ALFlH/1Kxh7fXiH+IYUAFAH5r1+kH/pQBQAUAfXPwD/5E/Uv+wnJ/wCioq+Sz7+MvT9Wf8jf7fD/AJPDlv8A2LKP/qVjD2+vEP8AEMKACgD8lf7c1T/n6/8AHF/wr/pq/wCJFvCv/oV/+V8T/wDLj/bj/ip945/9Dz/y2wf/AMzh/bmqf8/X/ji/4Uf8SLeFf/Qr/wDK+J/+XB/xU+8c/wDoef8Altg//mcP7c1T/n6/8cX/AAo/4kW8K/8AoV/+V8T/APLg/wCKn3jn/wBDz/y2wf8A8zn7F/8ABPbwD4T8efBjxPrHivSf7V1GPxRc2ySefLFtjFpaMFxGyjq7HOM81/zT/tkqj8MPE7AZBwN/smEq4ClWlD+LepLEYqDlzVvaSV404Kyko6XSu23+5+GXCGXePWAnxh4sU/7RzGhN4aFS8qHLQhGNWMOTDOjTdqlapLmcXN81nJpRS+7f+FGfCz/oVv8Ayeuf/jlf5L/8TJca/wDQb/5Tpf8Ays/Rf+Keng//ANCj/wAuMV/8vD/hRnws/wChW/8AJ65/+OUf8TJca/8AQb/5Tpf/ACsP+Keng/8A9Cj/AMuMV/8ALw/4UZ8LP+hW/wDJ65/+OUf8TJca/wDQb/5Tpf8AysP+Keng/wD9Cj/y4xX/AMvP5ca/9HY/xPCgAoA/dH/gmP8A8kF8W/8AY33X/pFZ1/x3f6Qd/wAnnyz/ALFdH/1Lxp/sh+zz/wCSLxX/AGFT/wDTVA/Rev8ACg/vAKACgD+Rev8A06D/AJfwoAKAP3R/4Jj/APJBfFv/AGN91/6RWdf8d3+kHf8AJ58s/wCxXR/9S8af7Ifs8/8Aki8V/wBhU/8A01QP0Xr/AAoP7wCgAoA//9k=")!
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
