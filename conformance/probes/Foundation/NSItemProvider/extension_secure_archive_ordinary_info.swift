// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func errorFields(_ error: (any Error)?) -> [String?] {
    guard let error = error as NSError? else { return [nil, nil, nil] }
    return [error.domain, String(error.code), error.localizedDescription]
}

func probe_Foundation_NSItemProvider_extension_secure_archive_ordinary_info(_ r: Recorder) {
    let item = NSExtensionItem()
    item.userInfo = ["ordinary": "metadata"]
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
        r.record("decoded_info", decoded?.userInfo?["ordinary"] as? String)
    } catch {
        r.record("unarchive", "error")
        r.record("unarchive_error", errorFields(error))
    }
}
