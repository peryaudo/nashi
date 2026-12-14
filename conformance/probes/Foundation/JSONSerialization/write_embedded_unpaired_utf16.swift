// SPDX-License-Identifier: Apache-2.0
// U21: verify that the NSString retains its unpaired surrogate before writing.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_write_embedded_unpaired_utf16(_ r: Recorder) {
    let units: [UInt16] = [0x0061, 0xD800, 0x0062]
    let string = NSString(characters: units, length: units.count)
    let storedUnits = (0..<string.length).map { string.character(at: $0) }
    r.record("utf16", storedUnits)
    guard storedUnits == units else { return }

    do {
        let data = try JSONSerialization.data(withJSONObject: [string], options: [])
        r.record("bytes", Array(data))
    } catch {
        let error = error as NSError
        r.record("errorDomain", error.domain)
        r.record("errorCode", error.code)
    }
}
