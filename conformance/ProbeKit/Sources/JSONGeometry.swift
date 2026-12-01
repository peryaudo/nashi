// SPDX-License-Identifier: Apache-2.0

import Foundation

// The set of geometry values (README.md, "Source sets"): what `Recorder.record` takes of the
// types of Core Graphics. A build leaves this file out where those types do not exist.

extension GeometryValues: ValueConversion {
    static func converting(_ value: Any, path: String, depth: Int) throws -> JSONValue? {
        switch value {
        case let v as CGFloat: return .number(Double(v))
        case let v as CGPoint:
            try JSONValue.checkNesting(of: value, path: path, depth: depth)
            return .array([.number(Double(v.x)), .number(Double(v.y))])
        case let v as CGSize:
            try JSONValue.checkNesting(of: value, path: path, depth: depth)
            return .array([.number(Double(v.width)), .number(Double(v.height))])
        case let v as CGRect:
            try JSONValue.checkNesting(of: value, path: path, depth: depth)
            return .array([
                .number(Double(v.origin.x)), .number(Double(v.origin.y)),
                .number(Double(v.size.width)), .number(Double(v.size.height)),
            ])
        default: return nil
        }
    }
}
