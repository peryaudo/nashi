// SPDX-License-Identifier: Apache-2.0
// What the error for a date as the whole value carries, if there is one.
import Foundation
import ProbeKit

// What an invalidValue error carries: the description and the coding path of its context,
// whether the context names an underlying error, and the type and the text of the value.
private func noteDetails(_ r: Recorder, _ body: () throws -> Data) {
    var kind = "none"
    var description: String? = nil
    var pathCount: Int? = nil
    var hasUnderlying: Bool? = nil
    var valueType: String? = nil
    var valueText: String? = nil
    do {
        _ = try body()
    } catch let error as EncodingError {
        switch error {
        case .invalidValue(let value, let context):
            kind = "invalidValue"
            description = context.debugDescription
            pathCount = context.codingPath.count
            hasUnderlying = context.underlyingError != nil
            valueType = String(describing: type(of: value))
            valueText = String(describing: value)
        @unknown default:
            kind = "unknownEncodingError"
        }
    } catch {
        kind = "other"
    }
    r.record("error", kind)
    r.record("debugDescription", description)
    r.record("pathCount", pathCount)
    r.record("hasUnderlyingError", hasUnderlying)
    r.record("valueType", valueType)
    r.record("valueText", valueText)
}

func probe_Foundation_PropertyListEncoder_top_level_error_details_date(_ r: Recorder) {
    let e = PropertyListEncoder()
    e.outputFormat = .xml
    noteDetails(r) { try e.encode(Date(timeIntervalSinceReferenceDate: 0)) }
}
