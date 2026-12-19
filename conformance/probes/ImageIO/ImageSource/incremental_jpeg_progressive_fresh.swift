// SPDX-License-Identifier: Apache-2.0
// Pillow Linux, 8 x 8 progressive JPEG, all prefix lengths.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_incremental_jpeg_progressive_fresh(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcpLDAxNDQ0Hyc5PTgyPC4zNDL/2wBDAQkJCQwLDBgNDRgyIRwhMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjL/wgARCAAIAAgDASIAAhEBAxEB/8QAFQABAQAAAAAAAAAAAAAAAAAAAAP/xAAVAQEBAAAAAAAAAAAAAAAAAAADBP/aAAwDAQACEAMQAAABkIE//8QAFxAAAwEAAAAAAAAAAAAAAAAAAAIEEv/aAAgBAQABBQKZdn//xAAaEQACAgMAAAAAAAAAAAAAAAABAgADBBET/9oACAEDAQE/AUpTIXraNkz/xAAbEQEAAAcAAAAAAAAAAAAAAAACAAEDBAUx4f/aAAgBAgEBPwHIudK5QGuR/8QAFhAAAwAAAAAAAAAAAAAAAAAAAAJB/9oACAEBAAY/Amh//8QAGBAAAgMAAAAAAAAAAAAAAAAAABEhQcH/2gAIAQEAAT8hv4LT/9oADAMBAAIAAwAAABAD/8QAGREBAAMBAQAAAAAAAAAAAAAAAREhMUEA/9oACAEDAQE/ED3QmUyiiDA57//EABkRAAMAAwAAAAAAAAAAAAAAAAERMQAhQf/aAAgBAgEBPxAm6BIWge7uf//EABcQAQADAAAAAAAAAAAAAAAAABEAseH/2gAIAQEAAT8QqrVxP//Z")!
    var observations: [[Any]] = []
    for length in 0...data.count {
        let source = CGImageSourceCreateIncremental(nil)
        CGImageSourceUpdateData(source, Data(data.prefix(length)) as CFData, false)
        observations.append([length, CGImageSourceGetType(source).map { String(describing: $0) } as Any, CGImageSourceGetCount(source), CGImageSourceGetStatus(source).rawValue, CGImageSourceGetStatusAtIndex(source, 0).rawValue, CGImageSourceCopyPropertiesAtIndex(source, 0, nil) != nil, CGImageSourceCreateImageAtIndex(source, 0, nil) != nil])
    }
    r.record("lengths", observations)
}
