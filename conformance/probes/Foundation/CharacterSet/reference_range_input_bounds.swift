// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_reference_range_input_bounds(_ r: Recorder) {
    let ranges = [NSRange(location: NSNotFound, length: 1), NSRange(location: 0x10FFFF, length: 2)]
    let fitsUnicode = ranges.map { range in
        range.location <= 0x10FFFF && range.length <= 0x110000 - range.location
    }
    r.record("fitsUnicode", fitsUnicode)
}
