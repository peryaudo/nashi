// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 52 x 36.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_birch_elm_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAEBAQEBAQEBAQEBAQECAgMCAgICAgQDAwIDBQQFBQUEBAQFBgcGBQUHBgQEBgkGBwgICAgIBQYJCgkICgcICAj/2wBDAQEBAQICAgQCAgQIBQQFCAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAj/wAARCAAkADQDAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD816/Hz/qoCgAoA+3vhB/yTvw9/wBt/wD0fJXxOb/7xL5fkj/iH/a9/wDKRPEP/cp/6g4Y9KrzT/NcKACgD816/SD/ANKAKACgD7e+EH/JO/D3/bf/ANHyV8Tm/wDvEvl+SP8AiH/a9/8AKRPEP/cp/wCoOGPSq80/zXCgAoA/JX+3NU/5+v8Axxf8K/6av+JFvCv/AKFf/lfE/wDy4/24/wCKn3jn/wBDz/y2wf8A8zh/bmqf8/X/AI4v+FH/ABIt4V/9Cv8A8r4n/wCXB/xU+8c/+h5/5bYP/wCZw/tzVP8An6/8cX/Cj/iRbwr/AOhX/wCV8T/8uD/ip945/wDQ8/8ALbB//M5+7X7Gvwv8DeLv2bfhx4h8Q6H/AGhrFx/aHnTfaZo9+2/uEX5UcKMKqjgdq/5L/wBppxnmfAXjfnfCfCdX6tl+G+rezp8sanL7TCYerP36qnN3nOUvek7XsrJJL+iuBPAbhTxeyql4ieIeE+u5xjeb21b2lWlz+yk6FP8Ad0J0qUeWlShH3YRvy80rybb+nv8AhRnws/6Fb/yeuf8A45X8H/8AEyXGv/Qb/wCU6X/ys+u/4p6eD/8A0KP/AC4xX/y8P+FGfCz/AKFb/wAnrn/45R/xMlxr/wBBv/lOl/8AKw/4p6eD/wD0KP8Ay4xX/wAvD/hRnws/6Fb/AMnrn/45R/xMlxr/ANBv/lOl/wDKw/4p6eD/AP0KP/LjFf8Ay8/lxr/0dj/E8KACgD+i79hH/k1P4V/9xP8A9OV1X/Cj+2T/AOUkeI/+5P8A9QMKf7wfQy/5Nrlv/cb/ANSKp9dV/mKf1AFABQB/IvX/AKdB/wAv4UAFAH9F37CP/Jqfwr/7if8A6crqv+FH9sn/AMpI8R/9yf8A6gYU/wB4PoZf8m1y3/uN/wCpFU+uq/zFP6gCgAoA/9k=")!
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
