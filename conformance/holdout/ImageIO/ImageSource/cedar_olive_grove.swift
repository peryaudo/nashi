// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 54 x 40.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_cedar_olive_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "R0lGODdhNgAoAIEAAOaqIyi0WhlQ3NIjRiwAAAAANgAoAEAI0gAHCBxIsKBBgwESKlzIsGHDgxAjDnRIsaJCiRgRWtzIUIDHjyBDihQJoKTJkyhTphzJsuVHlTBjmsxIUyDHmwlr0sR506VPkjKDovxJ1KPQoyWLEkV6VGdGnhydYoS6UapEqhatRsRaUStErhSV/mQqVKxPskHNukQrU21LtjHdsoQL0+tBsA7tasS7UG9Bvgz9EgTcV7BNwjkND0Cc2DDjAIoXM478mDJjuSPpqsQMVPNJziE9DwX9UrRJ0qVNA0BtVPVq1q5fo47NWgBt2K4DAgA7")!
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
