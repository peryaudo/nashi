// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 52 x 36.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_cedar_elm_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "R0lGODdhNAAkAIEAAOaqIyi0WhlQ3NIjRiwAAAAANAAkAEAIxAAHCBxIsKDBggESKlzIsCHDgxAjCnRIsWJCiRgRWty4UIDHjyBDigwJoKTJkyhTohzJsqVHlTBjlsxIcwDHmwFqZsTJ0aVPkjKDnvxJVIDQowB0YuS5UalEphadRoRaUSpEqhSL/kQqVKtPrkG9ugQrU2xLsjHNskQL0+pBrA7dGoTbUK5GugrtEsS7UO9Avnn92gScUzDhwn4PCx4MWO1Itiodi4ScUjJQyiYtg8Q8VPNLziU9fwYt2ihoAKVPoxatOiAAOw==")!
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
