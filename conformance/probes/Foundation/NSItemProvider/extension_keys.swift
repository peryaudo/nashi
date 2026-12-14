// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_extension_keys(_ r: Recorder) {
    r.record("title", NSExtensionItemAttributedTitleKey)
    r.record("body", NSExtensionItemAttributedContentTextKey)
    r.record("attachments", NSExtensionItemAttachmentsKey)
}
