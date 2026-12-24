// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_sha256_digest_description(_ r: Recorder) {
    let digest = SHA256.hash(data: Data("abc".utf8))
    r.record("description", digest.description)
    r.record("describing", String(describing: digest))
    r.record("interpolation", "<\(digest)>")
}
