// SPDX-License-Identifier: Apache-2.0
import CryptoKit
import Foundation
import ProbeKit

func probe_CryptoKit_Hashes_insecure_digest_description(_ r: Recorder) {
    r.record("sha1", Insecure.SHA1.hash(data: Data("abc".utf8)).description)
    r.record("md5", Insecure.MD5.hash(data: Data("abc".utf8)).description)
}
