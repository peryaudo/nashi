// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_insecure_code_description(_ r: Recorder) {
    let key = SymmetricKey(data: Data("key".utf8))
    let message = Data("abc".utf8)
    r.record("sha1", HMAC<Insecure.SHA1>.authenticationCode(for: message, using: key).description)
    r.record("md5", String(describing: HMAC<Insecure.MD5>.authenticationCode(for: message, using: key)))
}
