// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_edge_codable(_ r: Recorder) {
    let a = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    do {
        let data = try JSONEncoder().encode(a)
        r.record("encoded", String(decoding: data, as: UTF8.self))
        r.record("equal", try JSONDecoder().decode(UIEdgeInsets.self, from: data) == a)
    } catch { r.record("encodingError", true) }
    for (index, text) in ["[1,2,3]", "{}", "[]"].enumerated() {
        let result: String
        do {
            _ = try JSONDecoder().decode(UIEdgeInsets.self, from: Data(text.utf8))
            result = "success"
        } catch DecodingError.typeMismatch { result = "typeMismatch" }
        catch DecodingError.valueNotFound { result = "valueNotFound" }
        catch DecodingError.keyNotFound { result = "keyNotFound" }
        catch DecodingError.dataCorrupted { result = "dataCorrupted" }
        catch { result = "other" }
        r.record("decode" + String(index), result)
    }
}
