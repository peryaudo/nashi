// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 52 x 42.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_cedar_thyme_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "R0lGODdhNAAqAIEAAOaqIyi0WhlQ3NIjRiwAAAAANAAqAEAI0gAHCBxIsKDBggESKlzIsCHDgxAjCnRIsWJCiRgRWty4UIDHjyBDigwJoKTJkyhTohzJsqVHlTBjlnRJk6TMmycz6hzAsWeAnRl9cgSKUejGmkgF4FwKIGlNpjiJSjRqUWpEqhWtQsRKUetBrg69GgTb0ClNqDfNukQrU21LtjHdsoQLU+5IuirFaiSrUC9Bvgv9DgTcVzBPwj8NI04seLHhw4QfO1aMWDJiuyLxpsRsU7NJziA9nwT9UfRn0kpNN0WtejXp1qhTm44Nm7Vq2qoDAgA7")!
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
