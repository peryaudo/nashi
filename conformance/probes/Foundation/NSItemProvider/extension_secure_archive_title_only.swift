// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func errorFields(_ error: (any Error)?) -> [String?] {
    guard let error = error as NSError? else { return [nil, nil, nil] }
    return [error.domain, String(error.code), error.localizedDescription]
}

func probe_Foundation_NSItemProvider_extension_secure_archive_title_only(_ r: Recorder) {
    let item = NSExtensionItem()
    item.attributedTitle = NSAttributedString(string: "heading")
    let entry = item.userInfo?[NSExtensionItemAttributedTitleKey]
    r.record("title_entry_class", entry.map { String(describing: type(of: $0)) })
    r.record("title_entry_is_data", entry.map { $0 is Data })
    r.record("title_entry_is_attributed_string", entry.map { $0 is NSAttributedString })
    let bytes: Data?
    do {
        bytes = try NSKeyedArchiver.archivedData(withRootObject: item, requiringSecureCoding: true)
        r.record("archive", "success")
    } catch {
        bytes = nil
        r.record("archive", "error")
        r.record("archive_error", errorFields(error))
    }
    guard let bytes else {
        r.record("unarchive", "not_attempted")
        return
    }
    do {
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSExtensionItem.self, from: bytes)
        r.record("unarchive", decoded == nil ? "nil" : "success")
        r.record("decoded_title", decoded?.attributedTitle?.string)
    } catch {
        r.record("unarchive", "error")
        r.record("unarchive_error", errorFields(error))
    }
}
