// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_validity_with_unpaired_utf16(_ r: Recorder) {
    let units: [UInt16] = [0x0061, 0xD800, 0x0062]
    let string = NSString(characters: units, length: units.count)
    let storedUnits = (0..<string.length).map { string.character(at: $0) }
    r.record("utf16", storedUnits)
    guard storedUnits == units else { return }

    r.record("isValid", JSONSerialization.isValidJSONObject([string]))
}
