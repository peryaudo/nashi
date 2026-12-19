// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 56 x 40.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_cedar_spruce_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "R0lGODdhOAAoAIEAAOaqIyi0WhlQ3NIjRiwAAAAAOAAoAEAI1gAHCBxIsKDBgwESKlzIsKHDgxAjEnRIseJCiRgRWtzYUIDHjyBDihwJoKTJkyhTqhzJsiVIlTBjnsxIcyDHmwpr1sSJ06VPkjKDpvxJ9KPQoyaLFkWKVCdNnjedZoTKUSpGqhutSsRqUWtErhWVEmV6VOxPskLN+kQbVK1LtjLdtoQb0ytEsBTtasTLUK9Bvg39FgTcV7BNwjkNC0ScWDHjhIoXP4484HEAypblsqQLUzNQzig9iwQ9VPRL0idNn0ZdUrVR1q1dC4Ad2zVtALJn0859OyAAOw==")!
    let source = CGImageSourceCreateIncremental(nil)
    CGImageSourceUpdateData(source, data as CFData, false)
    r.record("before", CGImageSourceGetStatus(source).rawValue)
    CGImageSourceUpdateData(source, data as CFData, true)
    r.record("after", CGImageSourceGetStatus(source).rawValue)
}
