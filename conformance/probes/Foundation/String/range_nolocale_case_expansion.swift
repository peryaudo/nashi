// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_range_nolocale_case_expansion(_ r: Recorder) {
    func off(_ s: String, _ t: String, _ o: String.CompareOptions) -> [Int]? {
        guard let range = s.range(of: t, options: o, range: nil, locale: nil) else { return nil }
        return [range.lowerBound.utf16Offset(in: s), range.upperBound.utf16Offset(in: s)]
    }
    let ci: String.CompareOptions = .caseInsensitive
    r.record("sharpFwd", off("StSSst", "\u{DF}", ci))
    r.record("sharpBack", off("StSSst", "\u{DF}", [ci, .backwards]))
    r.record("ligFooCI", off("foo", "\u{FB03}", ci))
    r.record("ligFfiCI", off("ffi", "\u{FB03}", ci))
    r.record("ligFooLit", off("foo", "\u{FB03}", [ci, .literal]))
    r.record("ligFfiLit", off("ffi", "\u{FB03}", [ci, .literal]))
    r.record("ligInText", off("aFFIb", "\u{FB03}", ci))
}
