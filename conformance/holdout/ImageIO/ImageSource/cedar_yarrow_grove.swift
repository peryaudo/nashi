// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 54 x 42.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_cedar_yarrow_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "R0lGODdhNgAqAIEAAOaqIyi0WhlQ3NIjRiwAAAAANgAqAEAI1gAHCBxIsKBBgwESKlzIsGHDgxAjDnRIsaJCiRgRWtzIUIDHjyBDihQJoKTJkyhTphzJsuVHlTBjmnRJk6TMmygz6hTIsWfCnTp99gSaUSjHmkg94lxaMilSpkuJYjS6UapEqhatRsRaUStErhS9HgTr0GlNqDjN0kR7U61LtjLdtoQbUy5LujDFaiS7UG9Bvgz9EgTcVzBPwj8ND0Cc2DDjAIoXM478mPJkxY/tjsSrUrNNzic9hwSNUjRI0qFNK0XdVLUA1q1Vwwbg+jXs2rNx33Y9OyAAOw==")!
    let source = CGImageSourceCreateIncremental(nil)
    CGImageSourceUpdateData(source, data as CFData, false)
    r.record("before", CGImageSourceGetStatus(source).rawValue)
    CGImageSourceUpdateData(source, data as CFData, true)
    r.record("after", CGImageSourceGetStatus(source).rawValue)
}
