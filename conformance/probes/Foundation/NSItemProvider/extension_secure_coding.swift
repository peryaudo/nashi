// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_extension_secure_coding(_ r: Recorder) {
    r.record("supports_secure_coding", NSExtensionItem.supportsSecureCoding)
}
