// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_byte_counts(_ r: Recorder) {
    func counts<H: HashFunction>(_: H.Type) -> [Int] {
        let key = SymmetricKey(data: [UInt8](repeating: 1, count: 16))
        let digest = H.hash(data: Data())
        let code = HMAC<H>.authenticationCode(for: Data(), using: key)
        return [H.blockByteCount, H.Digest.byteCount, digest.withUnsafeBytes { $0.count }, code.byteCount]
    }
    r.record("functionByteCounts", [SHA256.byteCount, SHA384.byteCount, SHA512.byteCount, Insecure.SHA1.byteCount, Insecure.MD5.byteCount])
    r.record("blockByteCounts", [SHA256.blockByteCount, SHA384.blockByteCount, SHA512.blockByteCount,
                                 Insecure.SHA1.blockByteCount, Insecure.MD5.blockByteCount])
    r.record("sha256", counts(SHA256.self))
    r.record("sha384", counts(SHA384.self))
    r.record("sha512", counts(SHA512.self))
    r.record("sha1", counts(Insecure.SHA1.self))
    r.record("md5", counts(Insecure.MD5.self))
}
