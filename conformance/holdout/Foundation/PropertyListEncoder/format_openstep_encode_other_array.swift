// SPDX-License-Identifier: Apache-2.0
// encode(_:) with the format set to openStep, which the format's page calls unsupported for writing.
import Foundation
import ProbeKit

// The error of a failed encode: its kind, and for an EncodingError the description and the
// coding path of its context, for a CocoaError its code.
private func noteError(_ r: Recorder, _ body: () throws -> Data) {
    var kind = "none"
    var description: String? = nil
    var path: [String]? = nil
    var code: Int? = nil
    var count: Int? = nil
    do {
        count = try body().count
    } catch let error as EncodingError {
        switch error {
        case .invalidValue(_, let context):
            kind = "invalidValue"
            description = context.debugDescription
            path = context.codingPath.map { $0.stringValue }
        @unknown default:
            kind = "unknownEncodingError"
        }
    } catch let error as CocoaError {
        kind = "cocoa"
        code = error.code.rawValue
    } catch {
        kind = "other"
    }
    r.record("error", kind)
    r.record("debugDescription", description)
    r.record("path", path)
    r.record("code", code)
    r.record("hasOutput", count != nil)
}

func probe_Foundation_PropertyListEncoder_format_openstep_encode_other_array(_ r: Recorder) {
    let e = PropertyListEncoder()
    e.outputFormat = .openStep
    noteError(r) { try e.encode(["c", "d"]) }
}
