// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_quiet_harbor_printed_digests(_ r: Recorder) {
    func pattern(_ count: Int) -> [UInt8] { (0..<count).map { UInt8(($0 * 7 + 3) % 251) } }
    let text = Data("harbor lights at dusk".utf8)
    r.record("sha256", "\(SHA256.hash(data: text))")
    r.record("sha512", String(describing: SHA512.hash(data: Data())))
    r.record("md5", "\(Insecure.MD5.hash(data: Data()))")
    let key = SymmetricKey(data: pattern(24))
    r.record("code384", "\(HMAC<SHA384>.authenticationCode(for: Data(), using: key))")
    r.record("codeSha1", "\(HMAC<Insecure.SHA1>.authenticationCode(for: text, using: key))")
}
