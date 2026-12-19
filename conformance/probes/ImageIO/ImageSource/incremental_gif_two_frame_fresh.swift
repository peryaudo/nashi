// SPDX-License-Identifier: Apache-2.0
// Pillow Linux, 8 x 8 two-frame GIF, all prefix lengths.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_incremental_gif_two_frame_fresh(_ r: Recorder) {
    let data = Data(base64Encoded: "R0lGODlhCAAIAIEAANIjRgAAAAAAAAAAACH/C05FVFNDQVBFMi4wAwEAAAAh+QQACgAAACwAAAAACAAIAAAIDwABCBxIsKDBgwgTKkwYEAAh+QQBCgABACwAAAAACAAIAIEotFoAAAAAAAAAAAAIDwABCBxIsKDBgwgTKkwYEAA7")!
    var observations: [[Any]] = []
    for length in 0...data.count {
        let source = CGImageSourceCreateIncremental(nil)
        CGImageSourceUpdateData(source, Data(data.prefix(length)) as CFData, false)
        observations.append([length, CGImageSourceGetType(source).map { String(describing: $0) } as Any, CGImageSourceGetCount(source), CGImageSourceGetStatus(source).rawValue, CGImageSourceGetStatusAtIndex(source, 0).rawValue, CGImageSourceCopyPropertiesAtIndex(source, 0, nil) != nil, CGImageSourceCreateImageAtIndex(source, 0, nil) != nil])
    }
    r.record("lengths", observations)
}
