// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 52 x 42.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_birch_thyme_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAEBAQEBAQEBAQEBAQECAgMCAgICAgQDAwIDBQQFBQUEBAQFBgcGBQUHBgQEBgkGBwgICAgIBQYJCgkICgcICAj/2wBDAQEBAQICAgQCAgQIBQQFCAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAj/wAARCAAqADQDAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD816/Hz/qoCgAoA+3vhB/yTvw9/wBt/wD0fJXxOb/7xL5fkj/iH/a9/wDKRPEP/cp/6g4Y9KrzT/NcKACgD816/SD/ANKAKACgD7e+EH/JO/D3/bf/ANHyV8Tm/wDvEvl+SP8AiH/a9/8AKRPEP/cp/wCoOGPSq80/zXCgAoA/Lb/hJbH/AJ5Xf/fK/wCNf6s/8UzuO/8AoLwn/gyt/wDM5/2Wf8Vn/C7/AKAMw/8ABWH/APmoP+Elsf8Anld/98r/AI0f8UzuO/8AoLwn/gyt/wDM4f8AFZ/wu/6AMw/8FYf/AOag/wCElsf+eV3/AN8r/jR/xTO47/6C8J/4Mrf/ADOH/FZ/wu/6AMw/8FYf/wCaj9XP2avgv4p8efBTwX4r0i/0C2067+2eWlzLIsi7LuaM7gqMOqHueMV/j59KXxDwXhhx5j+Bs/jOri8J7LnlRSlTftaNOtHlc5U5O0akU7wXvJpXVm/8iPpQfRiz/wAeuOsd4scH1qNDLsx9l7OGJlOFePsKNPDT540qdamr1KMnHlqSvBxbs24r3T/hmjx3/wBBbwl/3/m/+NV/P3/E3/DX/Piv/wCA0/8A5afgX/FKPxE/6DcF/wCDK/8A8zB/wzR47/6C3hL/AL/zf/GqP+Jv+Gv+fFf/AMBp/wDy0P8AilH4if8AQbgv/Blf/wCZg/4Zo8d/9Bbwl/3/AJv/AI1R/wATf8Nf8+K//gNP/wCWh/xSj8RP+g3Bf+DK/wD8zH8/Ff8AeWfg4UAFAH9F37CP/Jqfwr/7if8A6crqv+FH9sn/AMpI8R/9yf8A6gYU/wB4PoZf8m1y3/uN/wCpFU+uq/zFP6gCgAoA/kXr/wBOg/5fwoAKAP6Lv2Ef+TU/hX/3E/8A05XVf8KP7ZP/AJSR4j/7k/8A1Awp/vB9DL/k2uW/9xv/AFIqn11X+Yp/UAUAFAH8i9f+nQf8v4UAFAH9F37CP/Jqfwr/AO4n/wCnK6r/AIUf2yf/ACkjxH/3J/8AqBhT/eD6GX/Jtct/7jf+pFU+uq/zFP6gCgAoA//Z")!
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    r.record("type", CGImageSourceGetType(source).map { String(describing: $0) })
    r.record("count", CGImageSourceGetCount(source))
    r.record("status", CGImageSourceGetStatus(source).rawValue)
    r.record("indexStatus", CGImageSourceGetStatusAtIndex(source, 0).rawValue)
}
