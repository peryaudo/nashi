// SPDX-License-Identifier: Apache-2.0
// Writer validity and data output at the reader's nesting boundary.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_writer_depth_boundary(_ r: Recorder) {
    var value: Any = NSNumber(value: 0)
    for depth in 1...513 {
        let array = NSMutableArray()
        array.add(value)
        value = array
        guard depth >= 512 else { continue }
        let valid = JSONSerialization.isValidJSONObject(array)
        r.record("valid\(depth)", valid)
        guard valid else { continue }
        do {
            let data = try JSONSerialization.data(withJSONObject: array, options: [])
            r.record("byteCount\(depth)", data.count)
        } catch {
            let error = error as NSError
            r.record("errorDomain\(depth)", error.domain)
            r.record("errorCode\(depth)", error.code)
        }
    }
}
