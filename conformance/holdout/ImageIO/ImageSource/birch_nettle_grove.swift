// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 52 x 38.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_birch_nettle_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAEBAQEBAQEBAQEBAQECAgMCAgICAgQDAwIDBQQFBQUEBAQFBgcGBQUHBgQEBgkGBwgICAgIBQYJCgkICgcICAj/2wBDAQEBAQICAgQCAgQIBQQFCAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAj/wAARCAAmADQDAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD816/Hz/qoCgAoA+3vhB/yTvw9/wBt/wD0fJXxOb/7xL5fkj/iH/a9/wDKRPEP/cp/6g4Y9KrzT/NcKACgD816/SD/ANKAKACgD7e+EH/JO/D3/bf/ANHyV8Tm/wDvEvl+SP8AiH/a9/8AKRPEP/cp/wCoOGPSq80/zXCgAoA/KD/hJb7/AJ5Wn/fLf41/0H/8UzuBP+gvF/8Agyj/APM5/wBGn/FZ/wAUf+gDL/8AwViP/moP+Elvv+eVp/3y3+NH/FM7gT/oLxf/AIMo/wDzOH/FZ/xR/wCgDL//AAViP/moP+Elvv8Anlaf98t/jR/xTO4E/wCgvF/+DKP/AMzh/wAVn/FH/oAy/wD8FYj/AOaj9sP2R/gv4W8efs9fD7xXq9/r9tqN39u8xLaWNY12X08Y2hkY9EHc85r/AJnv2gniHjfDDxezfgbIIwq4TCfV+SVZOVR+1wtGtLmcJU4u0qkkrQXupJ3d2/nsd9GLIPHqq/FjjCtWoZjmP8SGGlCFCPsF9WhyRq061RXp0YuXNUlebk1ZNRX0h/wzR4E/6C3i3/v/AA//ABqv40/4m/4l/wCfFD/wGp/8tOT/AIpR+Hf/AEG43/wZQ/8AmYP+GaPAn/QW8W/9/wCH/wCNUf8AE3/Ev/Pih/4DU/8Alof8Uo/Dv/oNxv8A4Mof/Mwf8M0eBP8AoLeLf+/8P/xqj/ib/iX/AJ8UP/Aan/y0P+KUfh3/ANBuN/8ABlD/AOZj+Z6v/Q9P8twoAKAP6Lv2Ef8Ak1P4V/8AcT/9OV1X/Cj+2T/5SR4j/wC5P/1Awp/vB9DL/k2uW/8Acb/1Iqn11X+Yp/UAUAFAH8i9f+nQf8v4UAFAH9F37CP/ACan8K/+4n/6crqv+FH9sn/ykjxH/wByf/qBhT/eD6GX/Jtct/7jf+pFU+uq/wAxT+oAoAKAP//Z")!
    let source = CGImageSourceCreateIncremental(nil)
    CGImageSourceUpdateData(source, data as CFData, false)
    r.record("before", CGImageSourceGetStatus(source).rawValue)
    CGImageSourceUpdateData(source, data as CFData, true)
    r.record("after", CGImageSourceGetStatus(source).rawValue)
}
