<!-- SPDX-License-Identifier: Apache-2.0 -->
# Holdout notes: Foundation/URLSessionChallenges

`silver_thicket_minimal` ended the oracle process and is discarded. A challenge sender that
implements only the three required methods received the unrecognized selector
`performDefaultHandlingForAuthenticationChallenge:`. The cases that reach that call answer `rejectProtectionSpace` (server trust, with a credential)
or `performDefaultHandling` without a proposed credential (Negotiate). Precondition: whenever the client would
call `performDefaultHandling(for:)`, the sender has to implement it.
`pewter_glacier_sparing` observes the answers of such a sender that do not need that call.
