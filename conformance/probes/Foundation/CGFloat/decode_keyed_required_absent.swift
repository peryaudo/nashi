// SPDX-License-Identifier: Apache-2.0
// A required CGFloat key that the object lacks; the optional key is present.
import Foundation
import ProbeKit

private struct Box: Decodable {
    let x: CGFloat
    let y: CGFloat
    let note: CGFloat?
}

func probe_Foundation_CGFloat_decode_keyed_required_absent(_ r: Recorder) {
    func run(_ key: String, _ json: String) {
        do {
            let b = try JSONDecoder().decode(Box.self, from: Data(json.utf8))
            r.record(key + "Error", "none")
            r.record(key + "X", b.x.bitPattern)
        } catch let DecodingError.keyNotFound(k, c) {
            r.record(key + "Error", "keyNotFound:" + k.stringValue)
            r.record(key + "Path", c.codingPath.map { $0.stringValue })
        } catch {
            r.record(key + "Error", "other")
        }
    }
    run("second", "{\"x\": 1, \"note\": 2}")
    run("first", "{\"y\": 1}")
    run("empty", "{}")
}
