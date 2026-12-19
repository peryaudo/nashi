// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 52 x 38.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_cedar_nettle_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "R0lGODdhNAAmAIEAAOaqIyi0WhlQ3NIjRiwAAAAANAAmAEAIyQAHCBxIsKDBggESKlzIsCHDgxAjCnRIsWJCiRgRWty4UIDHjyBDigwJoKTJkyhTohzJsqVHlTBjlsxIcwDHmwFqZsTJ0aVPkjKDnvxJVIDQowCK/kQqVCdGnhudSoRqUWpEqhWtQsRKUetBrg6V+mQaVKxLsjLNtkQbUy1LtjC9GgTbUK5GugrtEsS7UO9Avnn92gScUzDhwn4PCx4MePFhtyPhqoQsUnJKykAtm8QMUvNQzi89lwQdWjRpo6KTkk6tGjTr06wDAgA7")!
    let source = CGImageSourceCreateIncremental(nil)
    CGImageSourceUpdateData(source, data as CFData, false)
    r.record("before", CGImageSourceGetStatus(source).rawValue)
    CGImageSourceUpdateData(source, data as CFData, true)
    r.record("after", CGImageSourceGetStatus(source).rawValue)
}
