// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials
internal import _FoundationICU

extension Locale {
    /// The locale's standard exemplar set (Foundation/Locale memo, U12).
    public var exemplarCharacterSet: CharacterSet? {
        var status = U_ZERO_ERROR
        guard let data = swift_ulocdata_open(identifier, &status), status.rawValue <= 0 else { return nil }
        defer { swift_ulocdata_close(data) }

        guard let set = swift_ulocdata_getExemplarSet(
            data, nil, UInt32(USET_ADD_CASE_MAPPINGS), ULOCDATA_ES_STANDARD, &status
        ), status.rawValue <= 0 else { return nil }
        defer { swift_uset_close(set) }

        var characters = String.UnicodeScalarView()
        var buffer = [UChar](repeating: 0, count: 32)
        for index in 0..<swift_uset_getItemCount(set) {
            var start: UChar32 = 0
            var end: UChar32 = 0
            let capacity = Int32(buffer.count)
            var length = swift_uset_getItem(set, index, &start, &end, &buffer, capacity, &status)
            if status == U_BUFFER_OVERFLOW_ERROR {
                buffer = [UChar](repeating: 0, count: Int(length))
                status = U_ZERO_ERROR
                length = swift_uset_getItem(set, index, &start, &end, &buffer, length, &status)
            }
            guard status.rawValue <= 0 else { return nil }

            if length == 0 {
                for value in start...end {
                    if let scalar = Unicode.Scalar(Int(value)) {
                        characters.append(scalar)
                    }
                }
            } else {
                characters.append(contentsOf: String(decoding: buffer.prefix(Int(length)), as: UTF16.self).unicodeScalars)
            }
        }
        return CharacterSet(charactersIn: String(characters))
    }
}
