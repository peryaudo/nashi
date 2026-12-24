// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_output_widths_by_algorithm(_ r: Recorder) {
    func pattern(_ count: Int) -> [UInt8] { (0..<count).map { UInt8(($0 * 7 + 3) % 251) } }
    r.record("widths", [SHA512.byteCount, Insecure.MD5.byteCount, SHA384Digest.byteCount, Insecure.SHA1Digest.byteCount])
    r.record("chunks", [SHA384.blockByteCount, Insecure.SHA1.blockByteCount])
    let code = HMAC<Insecure.SHA1>.authenticationCode(for: pattern(3), using: SymmetricKey(data: pattern(3)))
    r.record("codeWidth", code.byteCount)
}
