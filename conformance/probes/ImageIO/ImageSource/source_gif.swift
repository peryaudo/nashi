// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, 48 x 32, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_source_gif(_ r: Recorder) {
    let data = Data(base64Encoded: "R0lGODdhMAAgAIEAAOaqIyi0WhlQ3NIjRiwAAAAAMAAgAEAIsgAHCBxIsKDBgQESKlzIsKHCgxAjOpxIUYDFixgzarwIoKPHjyBDetxIsqTIkygjqixIsSXDlTAHuJwZoKTNjChzgrzJU4DOnwBirqTpUqhKoi2NSkQ6USlEphN73gSqU6pNqjmtmsR6UitJriedHoTqUKxBsg3NskS7UC1Btm3dCoT7UK5MugHs3qWrF29NrxrBigQcWPBOwhgNH0ZsUfFHxhwdd4TcWDIAyj4tY7YMICAAOw==")!
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    r.record("type", CGImageSourceGetType(source).map { String(describing: $0) })
    r.record("count", CGImageSourceGetCount(source))
    r.record("status", CGImageSourceGetStatus(source).rawValue)
    r.record("indexStatus", CGImageSourceGetStatusAtIndex(source, 0).rawValue)
    r.record("primary", CGImageSourceGetPrimaryImageIndex(source))
    r.record("image", CGImageSourceCreateImageAtIndex(source, 0, nil) != nil)
    r.record("after", CGImageSourceGetStatus(source).rawValue)
    r.record("indexAfter", CGImageSourceGetStatusAtIndex(source, 0).rawValue)
}
