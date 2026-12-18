// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_coding_shapes(_ r: Recorder) {
    for (index, json) in (["[]", "[[1,2]]", "[[1,2],[3,4],[5,6]]", "[1,2,3,4]", "{}", "null"]).enumerated() {
        do {
            let value = try JSONDecoder().decode(CGRect.self, from: Data(json.utf8))
            r.record("decoded_\(index)", [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)])
        } catch let error as DecodingError {
            switch error {
            case .typeMismatch(_, let c): r.record("typeMismatch_\(index)", c.codingPath.map { $0.stringValue })
            case .valueNotFound(_, let c): r.record("valueNotFound_\(index)", c.codingPath.map { $0.stringValue })
            case .keyNotFound(_, let c): r.record("keyNotFound_\(index)", c.codingPath.map { $0.stringValue })
            case .dataCorrupted(let c): r.record("dataCorrupted_\(index)", c.codingPath.map { $0.stringValue })
            @unknown default: r.record("other_\(index)", true)
            }
        } catch { r.record("other_\(index)", true) }
    }
}
