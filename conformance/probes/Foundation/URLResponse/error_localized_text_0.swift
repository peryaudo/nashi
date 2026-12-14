// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_localized_text_0(_ r: Recorder) {
    // The oracle runs localized text probes with its configured en_US_POSIX locale.
    let url = URL(string: "https://example.com/a/b.txt")!
    let codes = [
        URLError.Code.appTransportSecurityRequiresSecureConnection.rawValue,
        URLError.Code.backgroundSessionInUseByAnotherProcess.rawValue,
        URLError.Code.backgroundSessionRequiresSharedContainer.rawValue,
        URLError.Code.backgroundSessionWasDisconnected.rawValue,
        URLError.Code.badServerResponse.rawValue,
        URLError.Code.badURL.rawValue,
        URLError.Code.callIsActive.rawValue,
        URLError.Code.cancelled.rawValue,
        URLError.Code.cannotCloseFile.rawValue,
        URLError.Code.cannotConnectToHost.rawValue,
        URLError.Code.cannotCreateFile.rawValue,
        URLError.Code.cannotDecodeContentData.rawValue,
    ]
    let samples: [[String: Any]] = [
        [:], [NSLocalizedDescriptionKey: "override"], [NSURLErrorFailingURLErrorKey: url],
    ]
    for code in codes {
        let fields: [[String?]] = samples.map { info in
            let error = URLError(URLError.Code(rawValue: code), userInfo: info)
            let bridged = error as NSError
            return [
                error.localizedDescription, bridged.localizedDescription,
                bridged.localizedFailureReason, bridged.localizedRecoverySuggestion,
            ]
        }
        r.record(String(code), fields)
    }
}
