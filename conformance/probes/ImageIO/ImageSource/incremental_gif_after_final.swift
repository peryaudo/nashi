// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, 48 x 32, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_incremental_gif_after_final(_ r: Recorder) {
    let data = Data(base64Encoded: "R0lGODdhMAAgAIEAAOaqIyi0WhlQ3NIjRiwAAAAAMAAgAEAIsgAHCBxIsKDBgQESKlzIsKHCgxAjOpxIUYDFixgzarwIoKPHjyBDetxIsqTIkygjqixIsSXDlTAHuJwZoKTNjChzgrzJU4DOnwBirqTpUqhKoi2NSkQ6USlEphN73gSqU6pNqjmtmsR6UitJriedHoTqUKxBsg3NskS7UC1Btm3dCoT7UK5MugHs3qWrF29NrxrBigQcWPBOwhgNH0ZsUfFHxhwdd4TcWDIAyj4tY7YMICAAOw==")!
    let source = CGImageSourceCreateIncremental(nil)
    CGImageSourceUpdateData(source, data as CFData, true)
    CGImageSourceUpdateData(source, Data(data.prefix(6)) as CFData, false)
    r.record("type", CGImageSourceGetType(source).map { String(describing: $0) })
    r.record("count", CGImageSourceGetCount(source))
    r.record("status", CGImageSourceGetStatus(source).rawValue)
    r.record("indexStatus", CGImageSourceGetStatusAtIndex(source, 0).rawValue)
}
