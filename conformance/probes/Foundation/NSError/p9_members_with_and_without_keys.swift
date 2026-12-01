// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p9_members_with_and_without_keys(_ r: Recorder) {
    let absent = NSError(domain: "probe.NSError.p9_members_with_and_without_keys", code: 9)
    let present = NSError(domain: "probe.NSError.p9_members_with_and_without_keys", code: 9, userInfo: [
        NSLocalizedRecoverySuggestionErrorKey: "P9-SUGGEST",
        NSLocalizedRecoveryOptionsErrorKey: ["One", "Two"],
        NSRecoveryAttempterErrorKey: "P9-ATTEMPTER",
        NSHelpAnchorErrorKey: "P9-HELP",
    ])
    r.record("absent_suggestion_is_nil", absent.localizedRecoverySuggestion == nil)
    r.record("absent_options_is_nil", absent.localizedRecoveryOptions == nil)
    r.record("absent_attempter_is_nil", absent.recoveryAttempter == nil)
    r.record("absent_help_is_nil", absent.helpAnchor == nil)
    r.record("suggestion", present.localizedRecoverySuggestion.map { [$0] } ?? [])
    r.record("options", present.localizedRecoveryOptions.map { [$0] } ?? [])
    r.record("attempter", present.recoveryAttempter as? String ?? "<not a String>")
    r.record("help", present.helpAnchor.map { [$0] } ?? [])
}
