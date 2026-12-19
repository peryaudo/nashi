// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_coding_shape_2(_ r: Recorder) {
    do {
        let value = try JSONDecoder().decode(CGAffineTransform.self, from: Data("{\"a\":1,\"b\":2,\"c\":3,\"d\":4,\"tx\":5,\"ty\":6}".utf8))
        r.record("components", values(value))
    } catch let error as DecodingError {
        let context: DecodingError.Context
        let kind: String
        switch error {
        case .typeMismatch(_, let c): kind = "typeMismatch"; context = c
        case .valueNotFound(_, let c): kind = "valueNotFound"; context = c
        case .keyNotFound(_, let c): kind = "keyNotFound"; context = c
        case .dataCorrupted(let c): kind = "dataCorrupted"; context = c
        @unknown default: r.record("error", "unknown"); return
        }
        r.record("error", kind)
        r.record("path", context.codingPath.map { $0.intValue.map(String.init) ?? $0.stringValue })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
