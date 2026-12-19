// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, 48 x 32, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_incremental_jpeg_fresh(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAIBAQEBAQIBAQECAgICAgQDAgICAgUEBAMEBgUGBgYFBgYGBwkIBgcJBwYGCAsICQoKCgoKBggLDAsKDAkKCgr/2wBDAQICAgICAgUDAwUKBwYHCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgr/wAARCAAgADADAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD5rr48/wBVAoAKAPpSvmz/AJrwoAKAPmuvpD/pQCgAoA+lK+bP+a8KACgD4/r/AGQP2AKACgD9dK/5iz/UAKACgD8i6/6dD/L8KACgD9dK/wCYs/1ACgAoA//Z")!
    var observations: [[Any]] = []
    for length in 0...data.count {
        let source = CGImageSourceCreateIncremental(nil)
        CGImageSourceUpdateData(source, Data(data.prefix(length)) as CFData, false)
        observations.append([length, CGImageSourceGetType(source).map { String(describing: $0) } as Any, CGImageSourceGetCount(source), CGImageSourceGetStatus(source).rawValue, CGImageSourceGetStatusAtIndex(source, 0).rawValue, CGImageSourceCopyPropertiesAtIndex(source, 0, nil) != nil, CGImageSourceCreateImageAtIndex(source, 0, nil) != nil])
    }
    r.record("lengths", observations)
}
