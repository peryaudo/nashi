// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 56 x 38.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_cedar_juniper_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "R0lGODdhOAAmAIEAAOaqIyi0WhlQ3NIjRiwAAAAAOAAmAEAI0gAHCBxIsKDBgwESKlzIsKHDgxAjEnRIseJCiRgRWtzYUIDHjyBDihwJoKTJkyhTqhzJsiVIlTBjnsxIcyDHmwpr1sSJ06VPkjKDpvxJ9KPQoyaLFkWKVCdNnjedZoTKUSpGqhutSsRqUWtErhWVEmV6VOxPskLN+kQbVK1LtjK9QgRLUa5GugztGsTbUG9Bvnn92gScU7BAwoUNI05o+PDixgMWB3DbEm5Myiwtw8QMVDNKziI9DwX9UvRJ0qVNl0RtVPVq1gJcv2YtGwDs2LIDAgA7")!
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
