// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 54 x 40.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_birch_olive_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAEBAQEBAQEBAQEBAQECAgMCAgICAgQDAwIDBQQFBQUEBAQFBgcGBQUHBgQEBgkGBwgICAgIBQYJCgkICgcICAj/2wBDAQEBAQICAgQCAgQIBQQFCAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAj/wAARCAAoADYDAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD816/Hz/qoCgAoA+ufgH/yJ+pf9hOT/wBFRV8ln38Zen6s/wCRv9vh/wAnhy3/ALFlH/1Kxh7fXiH+IYUAFAH5r1+kH/pQBQAUAfXPwD/5E/Uv+wnJ/wCioq+Sz7+MvT9Wf8jf7fD/AJPDlv8A2LKP/qVjD2+vEP8AEMKACgD8q/8AhKP+nH/yL/8AWr/bT/ilr/1Pf/LX/wC+D/qw/wCK4X/VMf8Al7/96B/wlH/Tj/5F/wDrUf8AFLX/AKnv/lr/APfAf8Vwv+qY/wDL3/70D/hKP+nH/wAi/wD1qP8Ailr/ANT3/wAtf/vgP+K4X/VMf+Xv/wB6H6i/sS/Cj/havwq8QeIf7f8A7B8nxDPZeT9l8/dttrZ927euP9ZjGO3Xmv8AGD9otV/4gfxtheE/+Rh7fCwxHtP4FuetXpcnJ++vb2PNzcyvzW5Va7/lXxy8PP8Aia3NqfiH7b+x/qtNYL2PL9a5vZynX9r7Tmw1r/WeXk5Hbk5ud81o/Yf/AAy5/wBTz/5TP/ttfwN/xOf/ANS3/wArf/cj8Z/4pDf9VD/5af8A3yH/AAy5/wBTz/5TP/ttH/E5/wD1Lf8Ayt/9yD/ikN/1UP8A5af/AHyH/DLn/U8/+Uz/AO20f8Tn/wDUt/8AK3/3IP8AikN/1UP/AJaf/fJ/OXX/AKAh/D4UAFAH7o/8Ex/+SC+Lf+xvuv8A0is6/wCO7/SDv+Tz5Z/2K6P/AKl40/2Q/Z5/8kXiv+wqf/pqgfovX+FB/eAUAFAH8i9f+nQf8v4UAFAH7o/8Ex/+SC+Lf+xvuv8A0is6/wCO7/SDv+Tz5Z/2K6P/AKl40/2Q/Z5/8kXiv+wqf/pqgfovX+FB/eAUAFAH/9k=")!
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
